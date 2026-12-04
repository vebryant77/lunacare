import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/period_repository.dart';
import '../mood_page.dart' as mood;
import 'partner_service.dart';

/// Snapshot yang sengaja dipublikasikan oleh pemilik data, bukan akses ke
/// dokumen profil atau riwayat kesehatan pasangan.
class PartnerSharingService {
  PartnerSharingService(this.backend, this.link);

  final PartnerService backend;
  final PartnerLink link;
  final _db = FirebaseFirestore.instance;
  static const _server = GetOptions(source: Source.server);

  String get uid => backend.uid;
  String get peerUid => link.creator == uid ? link.requester : link.creator;

  DocumentReference<Map<String, dynamic>> _shared(String owner) => _db
      .collection('partner_invites').doc(link.code)
      .collection('shared').doc(owner);

  Future<void> ensureConnected() async {
    backend.checkSession();
    final current = await backend.load();
    if (current == null || current.status != 'connected' ||
        current.code != link.code || current.creator != link.creator ||
        current.requester != link.requester || peerUid.isEmpty || peerUid == uid) {
      throw StateError('Koneksi pasangan sudah tidak aktif.');
    }
    backend.checkSession();
  }

  DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  Future<Map<String, dynamic>> loadDraft() async {
    await ensureConnected();
    final profile = await _db.collection('users').doc(uid).get(_server);
    backend.checkSession();
    final periods = await PeriodRepository.instance.getPeriods();
    backend.checkSession();
    final today = DateTime.now();
    final todayKey = dateKey(today);
    final todayMood = await mood.moodJournal.findByDate(today, uid: uid);
    backend.checkSession();

    final sorted = periods.where((p) => !_day(p.startDate).isAfter(_day(today)))
        .toList()..sort((a, b) => a.startDate.compareTo(b.startDate));
    final intervals = <int>[];
    for (var i = 1; i < sorted.length; i++) {
      final days = _day(sorted[i].startDate)
          .difference(_day(sorted[i - 1].startDate)).inDays;
      if (days > 0) {
        intervals.add(days);
      }
    }
    final average = intervals.isEmpty ? null :
    (intervals.fold<int>(0, (total, n) => total + n) / intervals.length).round();
    final length = average != null && average >= 1 && average <= 365 ? average : null;
    final start = sorted.isEmpty ? null : _day(sorted.last.startDate);
    final predicted = start != null && length != null
        ? dateKey(start.add(Duration(days: length))) : null;
    final rawName = profile.data()?['fullName'];
    final name = rawName is String ? rawName.trim() : '';
    final moodName = todayMood?.mood;
    final validMood = todayMood != null && dateKey(todayMood.date) == todayKey &&
        mood.moodOptions.any((option) => option.name == todayMood.mood);
    await ensureConnected();
    return {
      'displayName': name.isEmpty ? null : String.fromCharCodes(name.runes.take(80)),
      'cycleStart': start == null ? null : dateKey(start),
      'cycleLength': length,
      'predictedDate': predicted,
      'mood': validMood ? moodName : null,
      'moodDate': validMood ? todayKey : null,
    };
  }

  Future<Map<String, dynamic>?> readOwn() async {
    backend.checkSession();
    final doc = await _shared(uid).get(_server);
    backend.checkSession();
    return doc.data();
  }

  Future<Map<String, dynamic>?> readPeer() async {
    await ensureConnected();
    final doc = await _shared(peerUid).get(_server);
    backend.checkSession();
    await ensureConnected();
    return doc.data();
  }

  Future<void> publish(Map<String, dynamic> draft, Set<String> categories) async {
    await ensureConnected();
    final data = <String, dynamic>{
      'displayName': categories.contains('name') ? draft['displayName'] : null,
      'cycleStart': categories.contains('cycle') ? draft['cycleStart'] : null,
      'cycleLength': categories.contains('cycle') ? draft['cycleLength'] : null,
      'predictedDate': categories.contains('prediction') ? draft['predictedDate'] : null,
      'mood': categories.contains('mood') ? draft['mood'] : null,
      'moodDate': categories.contains('mood') ? draft['moodDate'] : null,
    };
    if (data.values.every((value) => value == null)) {
      throw StateError('Pilih minimal satu informasi yang tersedia.');
    }
    final invite = _db.collection('partner_invites').doc(link.code);
    await _db.runTransaction<void>((tx) async {
      backend.checkSession();
      final doc = await tx.get(invite);
      final current = doc.data();
      if (current == null || current['status'] != 'connected' ||
          current['createdBy'] != link.creator || current['requestedBy'] != link.requester) {
        throw StateError('Koneksi sudah tidak aktif.');
      }
      backend.checkSession();
      // Replace, not merge: unselected categories are removed from sharing.
      tx.set(_shared(uid), {...data, 'updatedAt': FieldValue.serverTimestamp()});
    });
    backend.checkSession();
  }

  Future<void> revoke() async {
    backend.checkSession();
    // Server acknowledgement, not an optimistic UI update.
    await _db.runTransaction<void>((tx) async {
      backend.checkSession();
      tx.delete(_shared(uid));
    });
    backend.checkSession();
  }
}
