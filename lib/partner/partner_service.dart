import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PartnerLink {
  final String code;
  final String creator;
  final String requester;
  final String status;
  final DateTime createdAt;

  PartnerLink(DocumentSnapshot<Map<String, dynamic>> snapshot)
      : code = snapshot.id,
        creator = snapshot.data()!['createdBy'] as String,
        requester = snapshot.data()!['requestedBy'] as String,
        status = snapshot.data()!['status'] as String,
        createdAt = (snapshot.data()!['createdAt'] as Timestamp).toDate();

  DateTime get expiresAt => createdAt.add(const Duration(hours: 24));
  bool get active => status == 'connected' ||
      ((status == 'open' || status == 'pending') &&
          DateTime.now().isBefore(expiresAt));
}

class PartnerService {
  PartnerService(this.uid);
  final String uid;
  final _db = FirebaseFirestore.instance;
  static const _server = GetOptions(source: Source.server);

  void checkSession() {
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Sesi akun telah berubah. Buka ulang halaman.');
    }
  }

  DocumentReference<Map<String, dynamic>> get _slot =>
      _db.collection('partner_slots').doc(uid);
  DocumentReference<Map<String, dynamic>> _invite(String code) =>
      _db.collection('partner_invites').doc(code);
  DocumentReference<Map<String, dynamic>> _settings(String code) => _db
      .collection('users').doc(uid).collection('settings').doc('partner_$code');

  Future<PartnerLink?> load() async {
    checkSession();
    final slot = await _slot.get(_server);
    checkSession();
    if (!slot.exists) return null;
    final doc = await _invite(slot.data()!['inviteId'] as String).get(_server);
    checkSession();
    if (!doc.exists) throw StateError('Koneksi tidak ditemukan.');
    final link = PartnerLink(doc);
    if (link.creator != uid && link.requester != uid) {
      throw StateError('Koneksi bukan milik akun ini.');
    }
    return link.active ? link : null;
  }

  // Read all documents before any transaction writes.
  Future<void> _requireFree(Transaction tx) async {
    final slot = await tx.get(_slot);
    if (!slot.exists) return;
    final old = await tx.get(_invite(slot.data()!['inviteId'] as String));
    if (old.exists && PartnerLink(old).active) {
      throw StateError('Masih ada undangan atau koneksi aktif.');
    }
  }

  Future<void> createInvite() async {
    checkSession();
    final random = Random.secure();
    final code = List.generate(16, (_) => random.nextInt(256)
        .toRadixString(16).padLeft(2, '0')).join().toUpperCase();
    await _db.runTransaction<void>((tx) async {
      checkSession();
      await _requireFree(tx);
      checkSession();
      tx.set(_invite(code), {
        'createdBy': uid,
        'requestedBy': '',
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.set(_slot, {'inviteId': code});
    });
    checkSession();
  }

  Future<void> requestConnection(String input) async {
    checkSession();
    final code = input.trim().toUpperCase();
    if (!RegExp(r'^[0-9A-F]{32}$').hasMatch(code)) {
      throw StateError('Kode undangan harus terdiri dari 32 karakter.');
    }
    await _db.runTransaction<void>((tx) async {
      checkSession();
      await _requireFree(tx);
      final doc = await tx.get(_invite(code));
      if (!doc.exists) throw StateError('Kode tidak tersedia.');
      final link = PartnerLink(doc);
      if (link.creator == uid) throw StateError('Kode milik sendiri.');
      if (link.status != 'open' || !link.active) {
        throw StateError('Kode sudah dipakai atau kedaluwarsa.');
      }
      checkSession();
      tx.update(_invite(code), {
        'requestedBy': uid,
        'status': 'pending',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.set(_slot, {'inviteId': code});
    });
    checkSession();
  }

  Future<void> respond(PartnerLink link, {required bool accept}) async {
    checkSession();
    await _db.runTransaction<void>((tx) async {
      checkSession();
      final doc = await tx.get(_invite(link.code));
      if (!doc.exists) throw StateError('Koneksi tidak ditemukan.');
      final current = PartnerLink(doc);
      if (current.creator != uid || current.status != 'pending' || !current.active) {
        throw StateError('Permintaan tidak lagi tersedia.');
      }
      checkSession();
      tx.update(_invite(link.code), {
        'status': accept ? 'connected' : 'closed',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    checkSession();
  }

  Future<void> close(PartnerLink link) async {
    checkSession();
    await _db.runTransaction<void>((tx) async {
      checkSession();
      final doc = await tx.get(_invite(link.code));
      if (!doc.exists) throw StateError('Koneksi tidak ditemukan.');
      final current = PartnerLink(doc);
      if (current.creator != uid && current.requester != uid) {
        throw StateError('Koneksi bukan milik akun ini.');
      }
      if (current.status == 'closed') return;
      checkSession();
      tx.update(_invite(link.code), {
        'status': 'closed',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    checkSession();
  }

  Future<Map<String, dynamic>> loadSettings(PartnerLink link) async {
    checkSession();
    final snap = await _settings(link.code).get(_server);
    checkSession();
    return snap.data() ?? {};
  }

  Future<void> saveSettings(PartnerLink link, Map<String, dynamic> values) async {
    checkSession();
    // Private preferences only, not authorization to share health data.
    await _settings(link.code).set(values, SetOptions(merge: true));
    checkSession();
  }
}
