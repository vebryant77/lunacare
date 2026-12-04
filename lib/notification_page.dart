import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'calendar_page.dart';
import 'mood_page.dart';
import 'services/period_repository.dart';

/// Pengingat dalam aplikasi, dihitung dari data akun yang sedang masuk.
/// Tidak menjadwalkan push notification atau notifikasi sistem operasi.
class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _ReminderItem {
  final IconData icon;
  final String title;
  final String message;
  final String action;
  final WidgetBuilder destination;

  const _ReminderItem({
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
    required this.destination,
  });
}

class _NotificationPageState extends State<NotificationPage> {
  final _uid = FirebaseAuth.instance.currentUser?.uid;
  List<_ReminderItem> _items = [];
  bool _loading = true;
  bool _partialError = false;
  bool _sessionUnavailable = false;

  bool get _sameSession =>
      _uid != null && FirebaseAuth.instance.currentUser?.uid == _uid;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Selisih hari kalender, bukan jumlah jam sejak tengah malam.
  int _daysBetween(DateTime start, DateTime end) =>
      DateTime.utc(end.year, end.month, end.day)
          .difference(DateTime.utc(start.year, start.month, start.day))
          .inDays;

  String _dateLabel(DateTime date) => formatPeriodDate(date);

  _ReminderItem? _periodReminder(List<PeriodEntry> records, DateTime today) {
    final starts = records
        .map((record) => DateUtils.dateOnly(record.startDate))
        .where((start) => !start.isAfter(today))
        .toSet()
        .toList()
      ..sort();

    _ReminderItem calendarReminder(String title, String message) =>
        _ReminderItem(
          icon: Icons.calendar_month_outlined,
          title: title,
          message: message,
          action: 'Buka kalender',
          destination: (_) => const CalendarPage(),
        );

    if (starts.isEmpty) {
      return calendarReminder(
        'Catat menstruasi pertamamu',
        'Tambahkan tanggal mulai menstruasi agar LunaCare dapat membangun '
            'riwayat siklusmu.',
      );
    }
    if (starts.length < 2) {
      return calendarReminder(
        'Lengkapi riwayat siklus',
        'Prediksi berdasarkan riwayat membutuhkan minimal dua tanggal '
            'mulai menstruasi yang berbeda.',
      );
    }

    int total = 0;
    for (int i = 1; i < starts.length; i++) {
      total += _daysBetween(starts[i - 1], starts[i]);
    }
    final average = (total / (starts.length - 1)).round();
    if (average <= 0) return null;
    final last = starts.last;
    final predicted = DateTime(last.year, last.month, last.day + average);
    final remaining = _daysBetween(today, predicted);
    final date = _dateLabel(predicted);

    if (remaining < 0) {
      return calendarReminder(
        'Perbarui catatan menstruasi',
        'Perkiraan tanggal $date sudah lewat ${-remaining} hari. '
            'Jika menstruasi sudah mulai, catat tanggal sebenarnya. '
            'Prediksi bukan diagnosis atau kepastian keterlambatan.',
      );
    }
    if (remaining == 0) {
      return calendarReminder(
        'Perkiraan menstruasi hari ini',
        'Berdasarkan riwayat, perkiraan menstruasi berikutnya adalah hari ini '
            '($date). Tanggal sebenarnya dapat berbeda.',
      );
    }
    if (remaining <= 3) {
      return calendarReminder(
        'Perkiraan menstruasi semakin dekat',
        'Perkiraan menstruasi berikutnya $date, sekitar $remaining hari lagi. '
            'Tanggal sebenarnya dapat berbeda.',
      );
    }
    return null;
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _items = [];
      _partialError = false;
      _sessionUnavailable = !_sameSession;
    });
    if (!_sameSession) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    final today = DateUtils.dateOnly(DateTime.now());
    final items = <_ReminderItem>[];
    bool failed = false;

    try {
      final records = await PeriodRepository.instance.getPeriods();
      if (_sameSession) {
        final reminder = _periodReminder(records, today);
        if (reminder != null) items.add(reminder);
      }
    } catch (_) {
      failed = true;
    }

    if (_sameSession) {
      try {
        final mood = await moodJournal.findByDate(today, uid: _uid);
        if (_sameSession && mood == null) {
          items.add(_ReminderItem(
            icon: Icons.sentiment_satisfied_alt_outlined,
            title: 'Bagaimana suasana hatimu hari ini?',
            message: 'Kamu belum mencatat mood hari ini. Yuk, luangkan '
                'waktu sejenak untuk mengenali perasaanmu.',
            action: 'Catat mood',
            destination: (_) => const MoodPage(),
          ));
        }
      } catch (_) {
        failed = true;
      }
    }

    if (!mounted) return;
    setState(() {
      _sessionUnavailable = !_sameSession;
      _items = _sessionUnavailable ? [] : items;
      _partialError = failed;
      _loading = false;
    });
  }

  Future<void> _open(_ReminderItem item) async {
    if (!_sameSession) {
      await _load();
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: item.destination),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          IconButton(
            tooltip: 'Perbarui notifikasi',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text('Pengingat untukmu',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      'Informasi berdasarkan catatan akunmu saat ini.',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 20),
                    if (_sessionUnavailable || !_sameSession)
                      const Text('Silakan masuk kembali untuk melihat notifikasi.')
                    else ...[
                      if (_partialError)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Sebagian data belum berhasil dimuat. '
                                    'Periksa koneksi dan coba lagi.'),
                                TextButton(onPressed: _load, child: const Text('Coba lagi')),
                              ],
                            ),
                          ),
                        ),
                      if (_items.isEmpty && !_partialError)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Column(
                            children: [
                              Icon(Icons.notifications_none_outlined,
                                  size: 56, color: scheme.primary),
                              const SizedBox(height: 16),
                              const Text('Tidak ada pengingat saat ini.'),
                            ],
                          ),
                        ),
                      for (final item in _items)
                        Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  backgroundColor: scheme.primaryContainer,
                                  child: Icon(item.icon, color: scheme.onPrimaryContainer),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 6),
                                      Text(item.message, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.5)),
                                      const SizedBox(height: 6),
                                      TextButton(onPressed: () => _open(item), child: Text(item.action)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      'Pengingat ini tersedia di dalam aplikasi. '
                      'Tidak mengirim notifikasi ketika aplikasi ditutup.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
