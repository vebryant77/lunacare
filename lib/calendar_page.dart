import 'package:flutter/material.dart';
import 'services/period_repository.dart';

// Kompatibilitas dengan navigasi versi sebelumnya.
class PeriodData {
  final DateTime start;
  final DateTime? end;

  const PeriodData({
    required this.start,
    this.end,
  });
}

String formatPeriodDate(DateTime date) {
  const months = [
    'Januari', 'Februari', 'Maret', 'April',
    'Mei', 'Juni', 'Juli', 'Agustus',
    'September', 'Oktober', 'November', 'Desember',
  ];

  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

class CalendarPage extends StatefulWidget {
  final DateTime? initialStart;
  final DateTime? initialEnd;

  const CalendarPage({
    super.key,
    this.initialStart,
    this.initialEnd,
  });

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final repository = PeriodRepository.instance;

  List<PeriodEntry> periods = [];
  DateTime visibleMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  bool loading = true;
  bool deleting = false;
  String? loadError;
  late final String? _pageUid;

  bool get _sameSession =>
      _pageUid != null && repository.currentUserId == _pageUid;

  @override
  void initState() {
    super.initState();
    _pageUid = repository.currentUserId;
    loadPeriods();
  }

  Future<bool> loadPeriods() async {
    if (!mounted) return false;

    setState(() {
      loading = true;
      loadError = null;
      periods = [];
    });

    try {
      if (!_sameSession) {
        throw StateError('Silakan masuk kembali untuk memuat riwayat.');
      }

      final data = await repository.getPeriods();

      if (!mounted) return false;
      if (!_sameSession) {
        throw StateError('Sesi pengguna telah berubah.');
      }

      setState(() {
        periods = data;
        loading = false;
      });
      return true;
    } catch (_) {
      if (!mounted) return false;

      setState(() {
        periods = [];
        loading = false;
        loadError = !_sameSession
            ? 'Silakan masuk kembali untuk melihat riwayat menstruasi.'
            : 'Gagal memuat riwayat. Periksa koneksi internet atau izin akses.';
      });
      return false;
    }
  }

  Widget _buildLoadError() {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 36, color: colors.error),
            const SizedBox(height: 12),
            Text(
              loadError!,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurface),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                await loadPeriods();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void changeMonth(int offset) {
    setState(() {
      visibleMonth = DateTime(
        visibleMonth.year,
        visibleMonth.month + offset,
      );
    });
  }

  bool sameDay(DateTime a, DateTime b) {
    return DateUtils.isSameDay(a, b);
  }

  bool isPeriodDay(DateTime date) {
    for (final period in periods) {
      final start = DateUtils.dateOnly(period.startDate);
      final end = DateUtils.dateOnly(
        period.endDate ?? period.startDate,
      );

      if (!date.isBefore(start) && !date.isAfter(end)) {
        return true;
      }
    }
    return false;
  }

  bool isStartDay(DateTime date) {
    return periods.any(
      (period) => sameDay(period.startDate, date),
    );
  }

  // ====================================================
  // TAMBAH / EDIT MENSTRUASI
  // ====================================================

  Future<void> openEditor({
    PeriodEntry? editing,
  }) async {
    if (loading || deleting || loadError != null) return;
    if (!_sameSession) {
      showMessage('Silakan masuk kembali ke akun.');
      return;
    }

    DateTime start = DateUtils.dateOnly(
      editing?.startDate ?? DateTime.now(),
    );

    DateTime? end = editing?.endDate;
    bool saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, updateSheet) {
            final colors = Theme.of(sheetContext).colorScheme;
            Future<void> pickStart() async {
              final selected = await showDatePicker(
                context: sheetContext,
                initialDate: start,
                firstDate: start.isBefore(DateTime(2020))
                    ? start
                    : DateTime(2020),
                lastDate: DateUtils.dateOnly(DateTime.now()),
                helpText: 'Tanggal Mulai Menstruasi',
              );

              if (selected == null ||
                  !sheetContext.mounted) {
                return;
              }

              updateSheet(() {
                start = DateUtils.dateOnly(selected);

                if (end != null && end!.isBefore(start)) {
                  end = null;
                }
              });
            }

            Future<void> pickEnd() async {
              final today = DateUtils.dateOnly(
                DateTime.now(),
              );

              final selected = await showDatePicker(
                context: sheetContext,
                initialDate: end ?? start,
                firstDate: start,
                lastDate: today,
                helpText: 'Tanggal Selesai Menstruasi',
              );

              if (selected != null &&
                  sheetContext.mounted) {
                updateSheet(() {
                  end = DateUtils.dateOnly(selected);
                });
              }
            }

            Future<void> save() async {
              if (saving) return;
              if (!_sameSession) {
                showMessage('Sesi pengguna berubah. Silakan masuk kembali.');
                return;
              }

              final today = DateUtils.dateOnly(
                DateTime.now(),
              );

              if (start.isAfter(today)) {
                showMessage(
                  'Tanggal mulai tidak boleh di masa depan.',
                );
                return;
              }

              if (end != null &&
                  (end!.isBefore(start) ||
                      end!.isAfter(today))) {
                showMessage(
                  'Tanggal selesai tidak valid.',
                );
                return;
              }

              // Cegah periode yang saling bertumpukan.
              final newEnd = end ?? start;

              for (final other in periods) {
                if (other.id == editing?.id) continue;

                final otherStart = other.startDate;
                final otherEnd =
                    other.endDate ?? other.startDate;

                final overlaps =
                    !newEnd.isBefore(otherStart) &&
                    !start.isAfter(otherEnd);

                if (overlaps) {
                  showMessage(
                    'Tanggal ini bertumpukan dengan '
                    'riwayat menstruasi lain.',
                  );
                  return;
                }
              }

              updateSheet(() {
                saving = true;
              });

              try {
                await repository.savePeriod(
                  PeriodEntry(
                    id: editing?.id,
                    startDate: start,
                    endDate: end,
                  ),
                );

                if (!mounted) return;

                if (sheetContext.mounted) {
                  Navigator.pop(sheetContext);
                }

                final refreshed = await loadPeriods();

                showMessage(
                  refreshed
                      ? (editing == null
                          ? 'Menstruasi berhasil dicatat.'
                          : 'Catatan menstruasi diperbarui.')
                      : 'Catatan tersimpan, tetapi riwayat gagal dimuat ulang.',
                );
              } catch (error) {
                showMessage(
                  error is StateError
                      ? error.message.toString()
                      : 'Gagal menyimpan. Periksa koneksi internet atau izin akses.',
                );

                if (sheetContext.mounted) {
                  updateSheet(() {
                    saving = false;
                  });
                }
              }
            }

            return PopScope(
              canPop: !saving,
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    22,
                    24,
                    22,
                    MediaQuery.of(sheetContext)
                            .viewInsets.bottom +
                        26,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        editing == null
                            ? 'Catat Menstruasi'
                            : 'Edit Menstruasi',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        'Masukkan tanggal berdasarkan '
                        'menstruasi yang benar-benar dialami.',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 24),

                      Text(
                        'Tanggal Mulai',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      dateSelector(
                        sheetContext,
                        text: formatPeriodDate(start),
                        onTap: saving ? null : pickStart,
                      ),

                      const SizedBox(height: 18),

                      Text(
                        'Tanggal Selesai (Opsional)',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      dateSelector(
                        sheetContext,
                        text: end == null
                            ? 'Belum dicatat'
                            : formatPeriodDate(end!),
                        onTap: saving ? null : pickEnd,
                      ),

                      if (end != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: saving ? null : () {
                              updateSheet(() {
                                end = null;
                              });
                            },
                            child: const Text(
                              'Kosongkan Tanggal Selesai',
                            ),
                          ),
                        ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: saving ? null : save,
                          icon: saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.save_outlined),
                          label: Text(
                            saving
                                ? 'Menyimpan...'
                                : 'Simpan Menstruasi',
                          ),
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: saving
                              ? null
                              : () => Navigator.pop(sheetContext),
                          child: const Text('Batal'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget dateSelector(BuildContext context, {
    required String text,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 13,
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ====================================================
  // HAPUS MENSTRUASI
  // ====================================================

  Future<void> deletePeriod(PeriodEntry period) async {
    if (loading || deleting || loadError != null) return;
    if (!_sameSession) {
      showMessage('Silakan masuk kembali ke akun.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Theme.of(dialogContext).colorScheme.surface,
          title: const Text('Hapus Menstruasi?'),
          content: Text(
            'Catatan ${formatPeriodDate(period.startDate)} '
            'akan dihapus.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true || period.id == null || deleting) {
      return;
    }
    if (!_sameSession) {
      showMessage('Sesi pengguna berubah. Silakan masuk kembali.');
      return;
    }

    setState(() => deleting = true);
    try {
      await repository.deletePeriod(period.id!);
      final refreshed = await loadPeriods();
      showMessage(refreshed
          ? 'Catatan menstruasi dihapus.'
          : 'Catatan dihapus, tetapi riwayat gagal dimuat ulang.');
    } catch (error) {
      showMessage(error is StateError
          ? error.message.toString()
          : 'Gagal menghapus catatan. Periksa koneksi internet atau izin akses.');
    } finally {
      if (mounted) setState(() => deleting = false);
    }
  }

  // ====================================================
  // GRID KALENDER
  // ====================================================

  Widget buildCalendar() {
    const weekdays = [
      'Sen', 'Sel', 'Rab', 'Kam',
      'Jum', 'Sab', 'Min',
    ];

    const months = [
      'Januari', 'Februari', 'Maret', 'April',
      'Mei', 'Juni', 'Juli', 'Agustus',
      'September', 'Oktober', 'November', 'Desember',
    ];

    final first = DateTime(
      visibleMonth.year,
      visibleMonth.month,
      1,
    );

    final days = DateTime(
      visibleMonth.year,
      visibleMonth.month + 1,
      0,
    ).day;

    final leadingBlanks = first.weekday - 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => changeMonth(-1),
                icon: Icon(
                  Icons.chevron_left,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              Expanded(
                child: Text(
                  '${months[visibleMonth.month - 1]} '
                  '${visibleMonth.year}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => changeMonth(1),
                icon: Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: weekdays
                .map(
                  (day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),

          const SizedBox(height: 10),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leadingBlanks + days,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              if (index < leadingBlanks) {
                return const SizedBox.shrink();
              }

              final day = index - leadingBlanks + 1;

              final date = DateTime(
                visibleMonth.year,
                visibleMonth.month,
                day,
              );

              final periodDay = isPeriodDay(date);
              final startDay = isStartDay(date);
              final isToday = DateUtils.isSameDay(
                date,
                DateTime.now(),
              );

              return Center(
                child: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: startDay
                        ? Theme.of(context).colorScheme.primary
                        : periodDay
                            ? Theme.of(context).colorScheme.secondaryContainer
                            : Colors.transparent,
                    shape: BoxShape.circle,
                    border: isToday && !startDay
                        ? Border.all(color: Theme.of(context).colorScheme.primary)
                        : null,
                  ),
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color: startDay
                          ? Theme.of(context).colorScheme.onPrimary
                          : periodDay
                              ? Theme.of(context).colorScheme.onSecondaryContainer
                              : Theme.of(context).colorScheme.onSurface,
                      fontSize: 12,
                      fontWeight: startDay || isToday
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 14),

          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              CalendarLegend(
                color: Theme.of(context).colorScheme.primary,
                text: 'Mulai Haid',
              ),
              CalendarLegend(
                color: Theme.of(context).colorScheme.secondaryContainer,
                text: 'Hari Haid',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ====================================================
  // CARD RIWAYAT
  // ====================================================

  Widget historyCard(PeriodEntry period) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              Icons.water_drop_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  formatPeriodDate(period.startDate),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  period.endDate == null
                      ? 'Tanggal selesai belum dicatat'
                      : 'Selesai: '
                        '${formatPeriodDate(period.endDate!)}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),

                if (period.duration != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Durasi: ${period.duration} hari',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),

          IconButton(
            tooltip: 'Edit',
            onPressed: deleting ? null : () => openEditor(editing: period),
            icon: Icon(
              Icons.edit_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),

          IconButton(
            tooltip: 'Hapus',
            onPressed: deleting ? null : () => deletePeriod(period),
            icon: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // BUILD
  // ====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Kalender Menstruasi',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang riwayat',
            onPressed: loading || deleting
                ? null
                : () async {
                    await loadPeriods();
                  },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: loading || deleting
          ? Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            )
          : loadError != null
              ? _buildLoadError()
              : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                20, 16, 20, 35,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pantau Siklus Menstruasimu',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    'Catat menstruasi dari bulan ke bulan '
                    'untuk melihat pola siklusmu.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 20),

                  buildCalendar(),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 49,
                    child: FilledButton.icon(
                      onPressed: deleting ? null : () => openEditor(),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text(
                        'Tambah Catatan Menstruasi',
                      ),
                    ),
                  ),

                  const SizedBox(height: 29),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Riwayat Menstruasi',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${periods.length} catatan',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 13),

                  if (periods.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius:
                            BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.event_note_outlined,
                            color: Theme.of(context).colorScheme.primary,
                            size: 32,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada catatan menstruasi',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...periods.reversed.map(historyCard),

                  const SizedBox(height: 13),

                  Text(
                    'Riwayat menstruasi disimpan di Cloud Firestore '
                    'sesuai akun LunaCare. Gunakan akun yang sama '
                    'untuk mengakses kembali riwayat. '
                    'Koneksi internet diperlukan untuk memuat dan menyimpan data.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class CalendarLegend extends StatelessWidget {
  final Color color;
  final String text;

  const CalendarLegend({
    super.key,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
