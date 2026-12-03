import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mood_page.dart' as mood;
import 'services/period_repository.dart';
import 'services/health_report_service.dart';
import 'theme/app_colors.dart';

// ======================================================
// LUNACARE - STATISTICS & CYCLE TRENDS
// ======================================================

// Warna UI mengikuti ColorScheme dari global theme.

const int minCycle = 21;
const int maxCycle = 35;

// ======================================================
// MODEL CYCLE POINT
// ======================================================

class CyclePoint {
  final DateTime startDate;
  final int length;

  const CyclePoint({
    required this.startDate,
    required this.length,
  });

  bool get outsideReference {
    return length < minCycle || length > maxCycle;
  }
}

// ======================================================
// HITUNG PANJANG SIKLUS
// ======================================================

List<CyclePoint> calculateCyclePoints(
  List<PeriodEntry> periods,
) {
  final sorted = List<PeriodEntry>.from(periods)
    ..sort(
      (a, b) => a.startDate.compareTo(b.startDate),
    );

  final result = <CyclePoint>[];

  for (int i = 1; i < sorted.length; i++) {
    final previous = DateTime(
      sorted[i - 1].startDate.year,
      sorted[i - 1].startDate.month,
      sorted[i - 1].startDate.day,
    );

    final current = DateTime(
      sorted[i].startDate.year,
      sorted[i].startDate.month,
      sorted[i].startDate.day,
    );

    final days = current.difference(previous).inDays;

    if (days > 0) {
      result.add(
        CyclePoint(
          startDate: current,
          length: days,
        ),
      );
    }
  }

  return result;
}

// ======================================================
// RATA-RATA SIKLUS
// ======================================================

double? averageCycle(List<CyclePoint> cycles) {
  if (cycles.isEmpty) return null;

  final total = cycles.fold<int>(
    0,
    (sum, item) => sum + item.length,
  );

  return total / cycles.length;
}

// ======================================================
// DATA DUMMY KHUSUS MENSTRUASI
// ======================================================

final List<PeriodEntry> demoPeriods = [
  PeriodEntry(
    startDate: DateTime(2026, 5, 3),
    endDate: DateTime(2026, 5, 7),
  ),
  PeriodEntry(
    startDate: DateTime(2026, 5, 31),
    endDate: DateTime(2026, 6, 4),
  ),
  PeriodEntry(
    startDate: DateTime(2026, 7, 2),
    endDate: DateTime(2026, 7, 6),
  ),
  PeriodEntry(
    startDate: DateTime(2026, 7, 27),
    endDate: DateTime(2026, 7, 31),
  ),
  PeriodEntry(
    startDate: DateTime(2026, 9, 7),
    endDate: DateTime(2026, 9, 11),
  ),
  PeriodEntry(
    startDate: DateTime(2026, 10, 6),
    endDate: DateTime(2026, 10, 10),
  ),
  PeriodEntry(
    startDate: DateTime(2026, 11, 4),
    endDate: DateTime(2026, 11, 8),
  ),
];

// ======================================================
// FORMAT TANGGAL
// ======================================================

String statsDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  return '${date.day} '
      '${months[date.month - 1]} '
      '${date.year}';
}

// ======================================================
// STATISTICS PAGE
// ======================================================

class StatisticsPage extends StatefulWidget {
  final DateTime? periodStart;
  final DateTime? periodEnd;

  const StatisticsPage({
    super.key,
    this.periodStart,
    this.periodEnd,
  });

  @override
  State<StatisticsPage> createState() {
    return _StatisticsPageState();
  }
}

class _StatisticsPageState extends State<StatisticsPage> {
  ColorScheme get _scheme => Theme.of(context).colorScheme;
  Color get _background => Theme.of(context).scaffoldBackgroundColor;
  _CycleChartPalette get _chart => _CycleChartPalette(_scheme);

  final PeriodRepository repository =
      PeriodRepository.instance;

  List<PeriodEntry> savedPeriods = [];

  bool loading = true;

  // Sakelar ini hanya mengatur data menstruasi.
  bool showDemoData = true;

  bool generatingPdf = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // ====================================================
  // AMBIL DATA MENSTRUASI
  // ====================================================

  Future<void> loadData() async {
    try {
      final result = await repository.getPeriods();

      if (!mounted) return;

      setState(() {
        savedPeriods = result;
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal membaca riwayat menstruasi: $error',
          ),
        ),
      );
    }
  }

  // ====================================================
  // SUMBER DATA MOOD
  // ====================================================
  //
  // SELALU menggunakan hasil input Catat Mood.
  // Tidak lagi mengambil demoMoods.
  //
  // ====================================================

  List<mood.MoodRecord> getMoodRecords() {
    final records = List<mood.MoodRecord>.from(
      mood.moodJournal.records,
    );

    records.sort(
      (a, b) => b.date.compareTo(a.date),
    );

    return records;
  }

  // ====================================================
  // HITUNG STATISTIK MOOD
  // ====================================================

  Map<String, int> countMoods(
    List<mood.MoodRecord> records,
  ) {
    final counts = <String, int>{};

    for (final option in mood.moodOptions) {
      counts[option.name] = 0;
    }

    for (final record in records) {
      counts[record.mood] =
          (counts[record.mood] ?? 0) + 1;
    }

    return counts;
  }

  // ====================================================
  // MOOD TERBANYAK
  // ====================================================

  String topMood(Map<String, int> counts) {
    if (counts.isEmpty) return '-';

    final maximum = counts.values.reduce(math.max);

    if (maximum == 0) return '-';

    final names = counts.entries
        .where((item) => item.value == maximum)
        .map((item) => item.key)
        .toList();

    return names.length > 1
        ? 'Seri'
        : names.first;
  }

  // ====================================================
  // DOWNLOAD HEALTH REPORT PDF
  // ====================================================

  Future<void> downloadHealthReport() async {
    if (generatingPdf) return;

    setState(() {
      generatingPdf = true;
    });

    try {
      final latestPeriods =
          await repository.getPeriods();

      if (!mounted) return;

      final periods = showDemoData
          ? List<PeriodEntry>.from(demoPeriods)
          : List<PeriodEntry>.from(latestPeriods);

      // PERBAIKAN:
      // PDF selalu mengambil mood input pengguna.
      final records = getMoodRecords();

      if (periods.isEmpty && records.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Belum ada data untuk dibuat laporan.',
            ),
          ),
        );

        return;
      }

      await HealthReportService.downloadReport(
        periods: periods,
        moodRecords: records,

        // Repository menstruasi saat ini masih
        // menggunakan data simulasi lokal.
        isDemoData: true,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal membuat Health Report: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          generatingPdf = false;
        });
      }
    }
  }

  // ====================================================
  // CARD UTAMA
  // ====================================================

  Widget card(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _scheme.outlineVariant),
      ),
      child: child,
    );
  }

  // ====================================================
  // JUDUL SECTION
  // ====================================================

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: _scheme.onSurface,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // ====================================================
  // CARD RINGKASAN
  // ====================================================

  Widget summaryCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 118,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: _scheme.primary,
            size: 24,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: _scheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              color: _scheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // LEGENDA GRAFIK
  // ====================================================

  Widget legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: _scheme.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  // ====================================================
  // GRAFIK DISTRIBUSI MOOD
  // ====================================================

  Widget moodBar(
    String name,
    int count,
    int maximum,
  ) {
    final fraction =
        maximum == 0 ? 0.0 : count / maximum;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          SizedBox(
            width: 85,
            child: Text(
              name,
              style: TextStyle(
                color: _scheme.onSurface,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: SizedBox(
                height: 13,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: _scheme.secondaryContainer),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: fraction,
                      child: Container(color: _scheme.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 24,
            child: Text(
              '$count',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: _scheme.onSurface,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // HAPUS RIWAYAT MOOD
  // ====================================================

  Future<void> deleteMood(
    mood.MoodRecord record,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Catatan Mood?'),
          content: Text(
            'Hapus catatan tanggal '
            '${mood.formatMoodDate(record.date)}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      mood.moodJournal.delete(record.date);

      if (mounted) {
        setState(() {});

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Catatan mood berhasil dihapus.',
            ),
          ),
        );
      }
    }
  }

  // ====================================================
  // ITEM RIWAYAT MOOD
  // ====================================================

  Widget moodHistory(mood.MoodRecord record) {
    String emoji = '🙂';

    for (final option in mood.moodOptions) {
      if (option.name == record.mood) {
        emoji = option.emoji;
        break;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: card(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 25),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.mood,
                    style: TextStyle(
                      color: _scheme.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    mood.formatMoodDate(record.date),
                    style: TextStyle(
                      color: _scheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                  if (record.note.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Text(
                      record.note,
                      style: TextStyle(
                        color: _scheme.onSurface,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Hapus mood',
              onPressed: () {
                deleteMood(record);
              },
              icon: Icon(
                Icons.delete_outline,
                color: _scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ====================================================
  // CARD UNDUH HEALTH REPORT
  // ====================================================

  Widget downloadCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: _scheme.primary.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _scheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.picture_as_pdf_outlined,
                  color: _scheme.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Health Report',
                      style: TextStyle(
                        color: _scheme.onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Laporan menstruasi dan mood',
                      style: TextStyle(
                        color: _scheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            'Isi laporan:',
            style: TextStyle(
              color: _scheme.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '• Ringkasan siklus menstruasi\n'
            '• Grafik Cycle Trends\n'
            '• Riwayat menstruasi\n'
            '• Distribusi dan riwayat mood',
            style: TextStyle(
              color: _scheme.onSurface,
              fontSize: 12,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 17),
          SizedBox(
            width: double.infinity,
            height: 49,
            child: FilledButton.icon(
              onPressed: generatingPdf
                  ? null
                  : downloadHealthReport,
              icon: generatingPdf
                  ? SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        color: _scheme.onPrimary,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.file_download_outlined,
                    ),
              label: Text(
                generatingPdf
                    ? 'Membuat PDF...'
                    : 'Unduh Health Report (PDF)',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: _scheme.primary,
                foregroundColor: _scheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Data siklus masih simulasi. '
            'Mood diambil dari catatan pengguna.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _scheme.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // BUILD HALAMAN
  // ====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Statistik & Riwayat',
          style: TextStyle(
            color: _scheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: loading
          ? Center(
              child: CircularProgressIndicator(
                color: _scheme.primary,
              ),
            )
          : AnimatedBuilder(
              // INI MEMANTAU PERUBAHAN MOOD
              animation: mood.moodJournal,
              builder: (context, _) {
                // =================================
                // DATA MENSTRUASI
                // =================================

                final periods = showDemoData
                    ? List<PeriodEntry>.from(demoPeriods)
                    : List<PeriodEntry>.from(savedPeriods);

                periods.sort(
                  (a, b) =>
                      a.startDate.compareTo(b.startDate),
                );

                final cycles = calculateCyclePoints(
                  periods,
                );

                final average = averageCycle(cycles);

                final latest = periods.isEmpty
                    ? null
                    : periods.last;

                final recentCycles = cycles.length > 6
                    ? cycles.sublist(cycles.length - 6)
                    : cycles;

                // =================================
                // DATA MOOD INPUT PENGGUNA
                // =================================

                final records = getMoodRecords();

                final counts = countMoods(records);

                int maxMoodCount = 0;

                for (final value in counts.values) {
                  maxMoodCount = math.max(
                    maxMoodCount,
                    value,
                  );
                }

                return RefreshIndicator(
                  color: _scheme.primary,
                  onRefresh: loadData,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      15,
                      20,
                      36,
                    ),
                    children: [
                      // ==============================
                      // HEADER
                      // ==============================

                      Text(
                        'Pantau Perkembanganmu',
                        style: TextStyle(
                          color: _scheme.onSurface,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        'Pantau siklus menstruasi '
                        'dan suasana hatimu.',
                        style: TextStyle(
                          color: _scheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ==============================
                      // MODE DEMO SIKLUS
                      // ==============================

                      card(
                        Row(
                          children: [
                            Icon(
                              Icons.science_outlined,
                              color: _scheme.primary,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Data Contoh Siklus',
                                    style: TextStyle(
                                      color: _scheme.onSurface,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Hanya untuk grafik menstruasi',
                                    style: TextStyle(
                                      color: _scheme.onSurfaceVariant,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Switch(
                              value: showDemoData,
                              activeThumbColor: _scheme.primary,
                              onChanged: (value) {
                                setState(() {
                                  showDemoData = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Catatan mood selalu menggunakan '
                        'data yang kamu simpan melalui '
                        'fitur Catat Mood.',
                        style: TextStyle(
                          color: _scheme.onSurfaceVariant,
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 27),

                      // ==============================
                      // RINGKASAN MENSTRUASI
                      // ==============================

                      sectionTitle(
                        'Ringkasan Menstruasi',
                      ),

                      const SizedBox(height: 13),

                      Row(
                        children: [
                          Expanded(
                            child: summaryCard(
                              title: 'Rata-rata Siklus',
                              value: average == null
                                  ? '-'
                                  : '${average.toStringAsFixed(1).replaceAll('.', ',')} hari',
                              icon: Icons.autorenew,
                            ),
                          ),

                          const SizedBox(width: 11),

                          Expanded(
                            child: summaryCard(
                              title: 'Durasi Haid Terakhir',
                              value: latest?.duration == null
                                  ? '-'
                                  : '${latest!.duration} hari',
                              icon: Icons.water_drop_outlined,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 27),

                      // ==============================
                      // CYCLE TRENDS
                      // ==============================

                      Row(
                        children: [
                          Expanded(
                            child: sectionTitle(
                              'Cycle Trends',
                            ),
                          ),
                          Icon(
                            Icons.insights_outlined,
                            color: _scheme.primary,
                          ),
                        ],
                      ),

                      const SizedBox(height: 13),

                      card(
                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tren Siklus Menstruasi',
                              style: TextStyle(
                                color: _scheme.onSurface,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              '${cycles.length} siklus tercatat',
                              style: TextStyle(
                                color: _scheme.onSurfaceVariant,
                                fontSize: 11,
                              ),
                            ),

                            const SizedBox(height: 20),

                            if (cycles.isEmpty)
                              SizedBox(
                                height: 210,
                                child: Center(
                                  child: Text(
                                    'Belum cukup data siklus.',
                                    style: TextStyle(
                                      color: _scheme.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              )
                            else ...[
                              SizedBox(
                                width: double.infinity,
                                height: 240,
                                child: CustomPaint(
                                  painter: CycleTrendPainter(
                                    cycles: recentCycles,
                                    colorScheme: _scheme,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              Wrap(
                                spacing: 15,
                                runSpacing: 8,
                                children: [
                                  legend(
                                    _chart.normal,
                                    'Dalam rentang',
                                  ),
                                  legend(
                                    _chart.warning,
                                    'Di luar acuan',
                                  ),
                                ],
                              ),
                            ],

                            const SizedBox(height: 17),

                            Divider(color: _scheme.outlineVariant),

                            const SizedBox(height: 12),

                            Text(
                              'Grafik menunjukkan panjang '
                              'siklus berdasarkan jarak '
                              'antara dua tanggal mulai '
                              'menstruasi.',
                              style: TextStyle(
                                color: _scheme.onSurface,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              'Area berarsir menunjukkan '
                              'rentang acuan umum 21–35 hari '
                              'untuk orang dewasa. '
                              'Penanda oranye bukan diagnosis.',
                              style: TextStyle(
                                color: _scheme.onSurfaceVariant,
                                fontSize: 11,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 27),

                      // ==============================
                      // RIWAYAT SIKLUS
                      // ==============================

                      sectionTitle('Riwayat Siklus'),

                      const SizedBox(height: 12),

                      if (cycles.isEmpty)
                        card(
                          Text(
                            'Belum ada riwayat siklus.',
                            style: TextStyle(
                              color: _scheme.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        )
                      else
                        ...cycles.reversed.take(6).map(
                          (cycle) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: 10,
                              ),
                              child: card(
                                Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: cycle.outsideReference
                                            ? _chart.warning.withValues(alpha: 0.15)
                                            : _scheme.secondaryContainer,
                                        borderRadius:
                                            BorderRadius.circular(11),
                                      ),
                                      child: Icon(
                                        Icons.calendar_month_outlined,
                                        color: cycle.outsideReference
                                            ? _chart.warning
                                            : _scheme.primary,
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${cycle.length} hari',
                                            style: TextStyle(
                                              color: _scheme.onSurface,
                                              fontSize: 14,
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            statsDate(cycle.startDate),
                                            style: TextStyle(
                                              color: _scheme.onSurfaceVariant,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    if (cycle.outsideReference)
                                      Icon(
                                        Icons.info_outline,
                                        color: _chart.warning,
                                        size: 20,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                      const SizedBox(height: 27),

                      // ==============================
                      // STATISTIK MOOD REAL-TIME
                      // ==============================

                      Divider(color: _scheme.outlineVariant),

                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: sectionTitle(
                              'Statistik Mood',
                            ),
                          ),
                          Icon(
                            Icons.mood_outlined,
                            color: _scheme.primary,
                          ),
                        ],
                      ),

                      const SizedBox(height: 13),

                      Row(
                        children: [
                          Expanded(
                            child: summaryCard(
                              title: 'Total Catatan',
                              value: '${records.length} hari',
                              icon: Icons.edit_calendar_outlined,
                            ),
                          ),

                          const SizedBox(width: 11),

                          Expanded(
                            child: summaryCard(
                              title: 'Mood Terbanyak',
                              value: topMood(counts),
                              icon: Icons.mood_outlined,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 27),

                      // ==============================
                      // DISTRIBUSI MOOD
                      // ==============================

                      sectionTitle('Distribusi Mood'),

                      const SizedBox(height: 12),

                      card(
                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            if (records.isEmpty)
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom: 15,
                                ),
                                child: Text(
                                  'Belum ada catatan mood. '
                                  'Silakan catat mood terlebih dahulu.',
                                  style: TextStyle(
                                    color: _scheme.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                              ),

                            ...mood.moodOptions.map(
                              (option) => moodBar(
                                option.name,
                                counts[option.name] ?? 0,
                                maxMoodCount,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 26),

                      // ==============================
                      // RIWAYAT MOOD
                      // ==============================

                      Row(
                        children: [
                          Expanded(
                            child: sectionTitle(
                              'Riwayat Mood',
                            ),
                          ),
                          Text(
                            '${records.length} catatan',
                            style: TextStyle(
                              color: _scheme.onSurfaceVariant,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      if (records.isEmpty)
                        card(
                          Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 18,
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.mood_outlined,
                                    color: _scheme.primary,
                                    size: 36,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Belum Ada Riwayat Mood',
                                    style: TextStyle(
                                      color: _scheme.onSurface,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Mood yang disimpan akan '
                                    'muncul di sini.',
                                    style: TextStyle(
                                      color: _scheme.onSurfaceVariant,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        ...records.take(8).map(moodHistory),

                      const SizedBox(height: 30),

                      // ==============================
                      // HEALTH REPORT
                      // ==============================

                      Divider(color: _scheme.outlineVariant),

                      const SizedBox(height: 20),

                      sectionTitle('Laporan Kesehatan'),

                      const SizedBox(height: 13),

                      downloadCard(),

                      const SizedBox(height: 20),

                      Text(
                        'Catatan mood masih disimpan '
                        'sementara di memori aplikasi. '
                        'Data akan hilang jika aplikasi '
                        'dijalankan ulang. '
                        'Penyimpanan permanen akan '
                        'diintegrasikan kemudian.',
                        style: TextStyle(
                          color: _scheme.onSurfaceVariant,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// ======================================================
// CUSTOM PAINTER - CYCLE TRENDS
// ======================================================

// Warna grafik dan legenda memakai palet yang sama.
class _CycleChartPalette {
  final ColorScheme scheme;

  const _CycleChartPalette(this.scheme);

  bool get isDark => scheme.brightness == Brightness.dark;
  Color get normal => isDark
      ? const Color(0xFFB5C3D6)
      : const Color(0xFF596579);
  Color get warning => isDark ? AppColors.darkWarning : AppColors.warning;
  Color get referenceBand => isDark
      ? const Color(0xFF453942)
      : const Color(0xFFEEE9ED);
  Color get grid => scheme.outlineVariant;
  Color get surface => scheme.surface;
  Color get text => scheme.onSurface;
  Color get textSoft => scheme.onSurfaceVariant;
}

class CycleTrendPainter extends CustomPainter {
  final List<CyclePoint> cycles;
  final ColorScheme colorScheme;

  CycleTrendPainter({
    required this.cycles,
    required this.colorScheme,
  });

  _CycleChartPalette get _chart => _CycleChartPalette(colorScheme);

  @override
  void paint(Canvas canvas, Size size) {
    if (cycles.isEmpty) return;

    const double left = 35;
    const double right = 18;
    const double top = 34;
    const double bottom = 45;

    final plotWidth = size.width - left - right;
    final plotHeight = size.height - top - bottom;

    if (plotWidth <= 0 || plotHeight <= 0) {
      return;
    }

    final minValue = cycles
        .map((item) => item.length)
        .reduce(math.min);

    final maxValue = cycles
        .map((item) => item.length)
        .reduce(math.max);

    final yMin =
        math.min(15, minValue - 5).toDouble();

    final yMax =
        math.max(45, maxValue + 5).toDouble();

    double getY(double days) {
      return top +
          (yMax - days) / (yMax - yMin) * plotHeight;
    }

    double getX(int index) {
      if (cycles.length == 1) {
        return left + plotWidth / 2;
      }

      return left +
          index * plotWidth / (cycles.length - 1);
    }

    // AREA RENTANG ACUAN
    canvas.drawRect(
      Rect.fromLTRB(
        left,
        getY(maxCycle.toDouble()),
        size.width - right,
        getY(minCycle.toDouble()),
      ),
      Paint()
        ..color = _chart.referenceBand,
    );

    // GRID HORIZONTAL
    for (int day = 15; day <= 60; day += 5) {
      if (day < yMin || day > yMax) continue;

      final y = getY(day.toDouble());

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        Paint()
          ..color = _chart.grid
          ..strokeWidth = 1,
      );

      paintText(
        canvas,
        '$day',
        Offset(4, y - 7),
        color: _chart.textSoft,
        fontSize: 10,
      );
    }

    // POSISI TITIK
    final points = <Offset>[];

    for (int i = 0; i < cycles.length; i++) {
      points.add(
        Offset(
          getX(i),
          getY(cycles[i].length.toDouble()),
        ),
      );
    }

    // GRID VERTIKAL
    for (final point in points) {
      canvas.drawLine(
        Offset(point.dx, top),
        Offset(point.dx, size.height - bottom),
        Paint()
          ..color = _chart.grid
          ..strokeWidth = 1,
      );
    }

    // GARIS MELENGKUNG
    if (points.length > 1) {
      final path = Path()
        ..moveTo(
          points.first.dx,
          points.first.dy,
        );

      for (int i = 1; i < points.length; i++) {
        final previous = points[i - 1];
        final current = points[i];

        final middleX =
            (previous.dx + current.dx) / 2;

        path.cubicTo(
          middleX,
          previous.dy,
          middleX,
          current.dy,
          current.dx,
          current.dy,
        );
      }

      canvas.drawPath(
        path,
        Paint()
          ..color = _chart.normal.withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // TITIK DAN LABEL
    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      final cycle = cycles[i];

      final outside = cycle.outsideReference;

      if (outside) {
        canvas.drawCircle(
          point,
          20,
          Paint()
            ..color = _chart.warning.withValues(alpha: 0.18),
        );

        canvas.drawCircle(
          point,
          12,
          Paint()
            ..color = _chart.warning.withValues(alpha: 0.27),
        );
      }

      canvas.drawCircle(
        point,
        8,
        Paint()..color = _chart.surface,
      );

      canvas.drawCircle(
        point,
        5.4,
        Paint()
          ..color = outside ? _chart.warning : _chart.normal,
      );

      final labelY = point.dy < top + 18
          ? point.dy + 12
          : point.dy - 29;

      paintCenteredText(
        canvas,
        '${cycle.length}',
        Offset(point.dx, labelY),
        color: outside
            ? _chart.warning
            : _chart.text,
        fontSize: 11,
        bold: true,
      );

      paintCenteredText(
        canvas,
        '${cycle.startDate.day}/${cycle.startDate.month}',
        Offset(
          point.dx,
          size.height - bottom + 17,
        ),
        color: _chart.textSoft,
        fontSize: 10,
      );
    }
  }

  // ====================================================
  // DRAW TEXT
  // ====================================================

  void paintText(
    Canvas canvas,
    String value,
    Offset offset, {
    required Color color,
    double fontSize = 11,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    painter.layout();
    painter.paint(canvas, offset);
  }

  // ====================================================
  // DRAW CENTERED TEXT
  // ====================================================

  void paintCenteredText(
    Canvas canvas,
    String value,
    Offset offset, {
    required Color color,
    double fontSize = 11,
    bool bold = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold
              ? FontWeight.bold
              : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    painter.layout();

    painter.paint(
      canvas,
      Offset(
        offset.dx - painter.width / 2,
        offset.dy,
      ),
    );
  }

  @override
  bool shouldRepaint(
    covariant CycleTrendPainter oldDelegate,
  ) {
    return true;
  }
}
