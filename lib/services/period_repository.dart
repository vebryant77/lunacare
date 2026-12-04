
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ======================================================
// LUNACARE - FIREBASE PERIOD REPOSITORY
// ======================================================
//
// Penyimpanan menstruasi menggunakan Cloud Firestore.
//
// Struktur:
// users/{uid}/menstrual_cycles/{cycleId}
//
// Mendukung:
// - Tambah catatan menstruasi
// - Edit catatan menstruasi
// - Hapus catatan menstruasi
// - Riwayat menstruasi
// - Statistik dan Cycle Trends
// - Pemisahan data berdasarkan UID pengguna
//
// ======================================================

// ======================================================
// MODEL DATA MENSTRUASI
// ======================================================

class PeriodEntry {
  final int? id;
  final DateTime startDate;
  final DateTime? endDate;

  const PeriodEntry({
    this.id,
    required this.startDate,
    this.endDate,
  });

  // Menghitung durasi menstruasi.
  int? get duration {
    if (endDate == null) {
      return null;
    }

    final start = DateTime.utc(
      startDate.year,
      startDate.month,
      startDate.day,
    );

    final end = DateTime.utc(
      endDate!.year,
      endDate!.month,
      endDate!.day,
    );

    return end.difference(start).inDays + 1;
  }

  // Mengubah objek menjadi data Firestore.
  Map<String, dynamic> toMap() {
    return {
      'startDate': dateKey(startDate),
      'endDate': endDate == null
          ? null
          : dateKey(endDate!),
    };
  }

  // Mengubah data Firestore menjadi objek PeriodEntry.
  factory PeriodEntry.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw StateError(
        'Data menstruasi tidak ditemukan.',
      );
    }

    return PeriodEntry(
      id: int.parse(document.id),

      startDate: DateUtils.dateOnly(
        DateTime.parse(data['startDate'] as String),
      ),

      endDate: data['endDate'] == null
          ? null
          : DateUtils.dateOnly(
              DateTime.parse(data['endDate'] as String),
            ),
    );
  }
}

// ======================================================
// FUNGSI FORMAT TANGGAL
// ======================================================

String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');

  return '$year-$month-$day';
}

// ======================================================
// REPOSITORY MENSTRUASI
// ======================================================

class PeriodRepository {
  PeriodRepository._();

  static final PeriodRepository instance =
      PeriodRepository._();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  FirebaseFirestore get _firestore =>
      FirebaseFirestore.instance;

  // ====================================================
  // UID PENGGUNA AKTIF
  // ====================================================

  String? get currentUserId => _auth.currentUser?.uid;

  String _requireUserId() {
    final uid = currentUserId;

    if (uid == null) {
      throw StateError(
        'Silakan masuk ke akun terlebih dahulu.',
      );
    }

    return uid;
  }

  void _checkSession(String uid) {
    if (currentUserId != uid) {
      throw StateError(
        'Sesi pengguna telah berubah. Silakan coba kembali.',
      );
    }
  }

  // ====================================================
  // REFERENSI COLLECTION FIRESTORE
  // ====================================================

  CollectionReference<Map<String, dynamic>>
      _periodCollection(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('menstrual_cycles');
  }

  // ====================================================
  // ID BERDASARKAN TANGGAL
  // ====================================================

  String _documentId(DateTime date) {
    return dateKey(date).replaceAll('-', '');
  }

  // ====================================================
  // AMBIL SELURUH RIWAYAT MENSTRUASI
  // ====================================================

  Future<List<PeriodEntry>> getPeriods() async {
    final uid = currentUserId;

    // Mendukung bypass login untuk preview UI.
    // Pengguna tanpa autentikasi tidak membaca database.
    if (uid == null) {
      return <PeriodEntry>[];
    }

    final snapshot = await _periodCollection(uid)
        .orderBy('startDate')
        .get(
          const GetOptions(source: Source.server),
        );

    _checkSession(uid);

    final result = snapshot.docs
        .map(
          (document) =>
              PeriodEntry.fromFirestore(document),
        )
        .toList();

    result.sort(
      (a, b) => a.startDate.compareTo(b.startDate),
    );

    return result;
  }

  // ====================================================
  // MENAMBAH ATAU MENGEDIT MENSTRUASI
  // ====================================================

  Future<void> savePeriod(PeriodEntry entry) async {
    final uid = _requireUserId();
    final collection = _periodCollection(uid);

    final start = DateUtils.dateOnly(entry.startDate);

    final end = entry.endDate == null
        ? null
        : DateUtils.dateOnly(entry.endDate!);

    // Validasi tanggal.
    if (end != null && end.isBefore(start)) {
      throw StateError(
        'Tanggal selesai tidak boleh sebelum '
        'tanggal mulai.',
      );
    }

    final newId = _documentId(start);
    final newReference = collection.doc(newId);

    final normalizedEntry = PeriodEntry(
      id: int.parse(newId),
      startDate: start,
      endDate: end,
    );

    // Transaction digunakan untuk mencegah tanggal
    // yang sama disimpan bersamaan dari dua perangkat.
    await _firestore.runTransaction<void>(
      (transaction) async {
        _checkSession(uid);

        // ==============================================
        // TAMBAH CATATAN BARU
        // ==============================================

        if (entry.id == null) {
          final existing = await transaction.get(
            newReference,
          );

          if (existing.exists) {
            throw StateError(
              'Sudah ada catatan menstruasi '
              'pada tanggal tersebut.',
            );
          }

          _checkSession(uid);

          transaction.set(newReference, {
            ...normalizedEntry.toMap(),
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });

          return;
        }

        // ==============================================
        // EDIT CATATAN LAMA
        // ==============================================

        final oldId = entry.id.toString();
        final oldReference = collection.doc(oldId);

        final oldDocument = await transaction.get(
          oldReference,
        );

        if (!oldDocument.exists) {
          throw StateError(
            'Catatan menstruasi tidak ditemukan.',
          );
        }

        // Jika tanggal mulai tidak berubah,
        // cukup perbarui dokumen yang sudah tersedia.
        if (oldId == newId) {
          _checkSession(uid);

          transaction.update(oldReference, {
            ...normalizedEntry.toMap(),
            'updatedAt': FieldValue.serverTimestamp(),
          });

          return;
        }

        // Jika tanggal mulai berubah,
        // periksa apakah tanggal baru sudah digunakan.
        final existing = await transaction.get(
          newReference,
        );

        if (existing.exists) {
          throw StateError(
            'Sudah ada catatan menstruasi '
            'pada tanggal tersebut.',
          );
        }

        _checkSession(uid);

        // Pindahkan dokumen ke ID tanggal yang baru.
        transaction.set(newReference, {
          ...normalizedEntry.toMap(),
          'createdAt': oldDocument.data()?['createdAt'] ??
              FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        transaction.delete(oldReference);
      },
    );

    _checkSession(uid);
  }

  // ====================================================
  // HAPUS MENSTRUASI
  // ====================================================

  Future<void> deletePeriod(int id) async {
    final uid = _requireUserId();

    final reference = _periodCollection(uid)
        .doc(id.toString());

    await _firestore.runTransaction<void>(
      (transaction) async {
        _checkSession(uid);

        final document = await transaction.get(reference);

        _checkSession(uid);

        if (document.exists) {
          transaction.delete(reference);
        }
      },
    );

    _checkSession(uid);
  }

  // ====================================================
  // AMBIL MENSTRUASI TERAKHIR
  // ====================================================

  Future<PeriodEntry?> getLatestPeriod() async {
    final periods = await getPeriods();

    if (periods.isEmpty) {
      return null;
    }

    return periods.last;
  }
}
