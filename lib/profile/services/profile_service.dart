import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import '../../services/period_repository.dart' show dateKey;

class ProfileService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UserProfile? _currentProfile;
  String? _cachedUid;

  UserProfile? get currentProfile =>
      _cachedUid == _auth.currentUser?.uid ? _currentProfile : null;
  bool get hasProfile => currentProfile != null;

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Pengguna belum login.');
    return user;
  }

  DocumentReference<Map<String, dynamic>> _document(String uid) =>
      _db.collection('users').doc(uid);

  void _checkSession(String uid) {
    if (_auth.currentUser?.uid != uid) {
      throw StateError('Sesi pengguna telah berubah.');
    }
  }

  Future<UserProfile?> loadProfile() async {
    final user = _requireUser();
    clearProfile();
    // Jangan menganggap profil tidak ada hanya karena perangkat offline.
    final snapshot = await _document(user.uid).get(
      const GetOptions(source: Source.server),
    );
    _checkSession(user.uid);
    final data = snapshot.data();
    if (data == null) return null;
    final profile = UserProfile.fromMap(data).copyWith(email: user.email);
    _cachedUid = user.uid;
    _currentProfile = profile;
    return profile;
  }

  // Onboarding menyimpan tanggal lokal dalam format ISO 8601.
  // Ambil bagian tanggal agar tidak bergeser karena zona waktu.
  String? _onboardingPeriodDate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;

    final match = RegExp(r'^(\d{4}-\d{2}-\d{2})(?:T|$)').firstMatch(value);
    if (match == null) {
      throw StateError('Tanggal menstruasi awal tidak valid.');
    }
    final key = match.group(1)!;
    final date = DateTime.tryParse(key);
    if (date == null || dateKey(date) != key ||
        key.compareTo(dateKey(DateTime.now())) > 0) {
      throw StateError('Tanggal menstruasi awal tidak valid.');
    }
    return key;
  }

  Future<void> saveProfile(UserProfile profile) async {
    final user = _requireUser();
    final saved = profile.copyWith(email: user.email);
    final ref = _document(user.uid);

    await _db.runTransaction<void>((transaction) async {
      _checkSession(user.uid);
      final existing = await transaction.get(ref);

      // Hanya buat catatan awal pada pembuatan profil baru.
      // Login ulang atau pengubahan profil tidak membuat catatan lagi.
      final initialDate = existing.exists
          ? null
          : _onboardingPeriodDate(saved.lastPeriodDate);
      final initialRef = initialDate == null
          ? null
          : ref.collection('menstrual_cycles')
              .doc(initialDate.replaceAll('-', ''));
      final initialSnapshot = initialRef == null
          ? null
          : await transaction.get(initialRef);

      // Firestore mewajibkan seluruh pembacaan sebelum penulisan.
      _checkSession(user.uid);
      transaction.set(ref, {
        ...saved.toMap(),
        if (!existing.exists) 'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (initialRef != null && initialDate != null &&
          initialSnapshot?.exists == false) {
        // Durasi rata-rata bukan bukti tanggal selesai aktual.
        transaction.set(initialRef, {
          'startDate': initialDate,
          'endDate': null,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });
    _checkSession(user.uid);
    _cachedUid = user.uid;
    _currentProfile = saved;
  }

  Future<void> updateProfile(UserProfile profile) async {
    final user = _requireUser();
    // Hanya field yang memang dapat diubah melalui EditProfilePage.
    await _document(user.uid).update({
      'fullName': profile.fullName,
      'username': profile.username,
      'height': profile.height,
      'weight': profile.weight,
      'additionalNotes': profile.additionalNotes,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    _checkSession(user.uid);
    _cachedUid = user.uid;
    _currentProfile = profile.copyWith(email: user.email);
  }

  void clearProfile() {
    _currentProfile = null;
    _cachedUid = null;
  }
}
