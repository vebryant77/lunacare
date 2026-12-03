
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PartnerPage extends StatefulWidget {
  const PartnerPage({super.key});

  @override
  State<PartnerPage> createState() => _PartnerPageState();
}

class _PartnerPageState extends State<PartnerPage> {
  bool isConnected = false;
  bool periodReminder = false;
  bool dailyReminder = false;
  bool wellnessReminder = false;

  bool isPending = false;
  bool isLoading = true;
  bool isBusy = false;
  bool notificationsEnabled = false;

  bool shareCycle = false;
  bool sharePeriod = false;
  bool shareSymptoms = false;
  bool shareMood = false;

  String? loadError;

  static const String ownPartnerCode = 'LC7284';
  static const String samplePartnerCode = 'LC5821';
  static const String samplePartnerName = 'Contoh Pasangan';

  static const Color pink = Color(0xFFD97E9E);
  static const Color pinkDark = Color(0xFFC85F87);
  static const Color pinkLight = Color(0xFFFFEAF1);

  TimeOfDay periodTime =
      const TimeOfDay(hour: 8, minute: 0);

  TimeOfDay dailyTime =
      const TimeOfDay(hour: 19, minute: 0);

  TimeOfDay wellnessTime =
      const TimeOfDay(hour: 12, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadPartnerStatus();
  }

  // ==========================================
  // LOCAL STORAGE
  // ==========================================

  Future<void> _loadPartnerStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        isConnected =
            prefs.getBool('partnerConnected') ?? false;

        periodReminder =
            prefs.getBool('periodReminder') ?? false;

        dailyReminder =
            prefs.getBool('dailyReminder') ?? false;

        wellnessReminder =
            prefs.getBool('wellnessReminder') ?? false;

        isPending = !isConnected &&
            (prefs.getBool('partnerPending') ?? false);

        notificationsEnabled =
            prefs.getBool('partnerNotifications') ?? false;

        shareCycle =
            prefs.getBool('partnerShareCycle') ?? false;

        sharePeriod =
            prefs.getBool('partnerSharePeriod') ?? false;

        shareSymptoms =
            prefs.getBool('partnerShareSymptoms') ?? false;

        shareMood =
            prefs.getBool('partnerShareMood') ?? false;

        periodTime = _readReminderTime(prefs, 'period', 8);
        dailyTime = _readReminderTime(prefs, 'daily', 19);
        wellnessTime = _readReminderTime(prefs, 'wellness', 12);

        isLoading = false;
        loadError = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = 'Pengaturan pasangan gagal dimuat.';
      });
    }
  }

  Future<void> _savePartnerStatus(bool status) async {
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setBool(
      'partnerConnected',
      status,
    );

    if (!saved) {
      throw StateError('Status pasangan gagal disimpan.');
    }
  }

  Future<void> _saveReminderSetting(
    String key,
    bool value,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setBool(key, value);

    if (!saved) {
      throw StateError('Pengaturan gagal disimpan.');
    }
  }

  TimeOfDay _readReminderTime(
    SharedPreferences prefs,
    String key,
    int defaultHour,
  ) {
    final hour =
        prefs.getInt('${key}Hour') ?? defaultHour;

    final minute =
        prefs.getInt('${key}Minute') ?? 0;

    return TimeOfDay(
      hour: hour.clamp(0, 23).toInt(),
      minute: minute.clamp(0, 59).toInt(),
    );
  }

  Future<void> _saveReminderTime(
    String key,
    TimeOfDay time,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final hourSaved = await prefs.setInt(
      '${key}Hour',
      time.hour,
    );

    final minuteSaved = await prefs.setInt(
      '${key}Minute',
      time.minute,
    );

    if (!hourSaved || !minuteSaved) {
      throw StateError('Waktu pengingat gagal disimpan.');
    }
  }

  // ==========================================
  // COMMON UI
  // ==========================================

  void _showPartnerMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  ButtonStyle _partnerButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: pink,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  ButtonStyle _partnerOutlineStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: pinkDark,
      side: const BorderSide(color: pink),
      padding: const EdgeInsets.all(18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  Widget _dialogTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: pinkDark,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _closeButton(BuildContext dialogContext) {
    return ElevatedButton(
      style: _partnerButtonStyle(),
      onPressed: () {
        Navigator.pop(dialogContext);
      },
      child: const Text('Tutup'),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: pinkDark,
      ),
    );
  }

  Widget _smallNote(String message) {
    return Text(
      message,
      style: const TextStyle(
        fontSize: 12,
        color: Colors.grey,
      ),
    );
  }

  // ==========================================
  // INVITE PARTNER AND COPY CODE
  // ==========================================

  void _showInvitePartner() {
    bool copied = false;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Undang Pasanganmu'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.favorite,
                      color: pink,
                      size: 50,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Bagikan kode ini kepada pasanganmu.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    const SelectableText(
                      ownPartnerCode,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: pinkDark,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: _partnerButtonStyle(),
                      icon: Icon(
                        copied ? Icons.check : Icons.copy,
                      ),
                      label: Text(
                        copied ? 'Berhasil Disalin!' : 'Salin Kode',
                      ),
                      onPressed: () async {
                        try {
                          await Clipboard.setData(
                            const ClipboardData(
                              text: ownPartnerCode,
                            ),
                          );

                          if (!context.mounted) return;

                          setDialogState(() {
                            copied = true;
                          });
                        } catch (_) {
                          _showPartnerMessage(
                            'Kode pasangan gagal disalin.',
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Contoh kode undangan. Kode unik setiap akun '
                      'memerlukan integrasi dengan server.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Tutup'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ==========================================
  // ENTER PARTNER CODE
  // ==========================================

  Future<void> _showEnterPartnerCode() async {
    String partnerCode = '';
    String? errorText;

    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: pink,
      foregroundColor: Colors.white,
      elevation: 0,
      minimumSize: const Size(110, 45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );

    final code = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFFF8FB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Column(
                children: [
                  Icon(
                    Icons.favorite,
                    color: pink,
                    size: 45,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Masukkan Kode Pasangan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: pinkDark,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Masukkan kode yang dibagikan oleh pasanganmu.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      onChanged: (value) {
                        partnerCode = value;

                        if (errorText != null) {
                          setDialogState(() {
                            errorText = null;
                          });
                        }
                      },
                      textCapitalization:
                          TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: 'Masukkan kode pasanganmu',
                        errorText: errorText,
                        errorMaxLines: 3,
                        prefixIcon: const Icon(
                          Icons.favorite_border,
                          color: pink,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: pink),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: pinkDark,
                            width: 2,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Kode pasangan untuk simulasi: $samplePartnerCode',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                ElevatedButton(
                  style: buttonStyle,
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: buttonStyle,
                  onPressed: () {
                    final normalizedCode =
                        partnerCode.trim().toUpperCase();

                    if (normalizedCode.isEmpty) {
                      setDialogState(() {
                        errorText =
                            'Masukkan kode pasangan terlebih dahulu.';
                      });
                      return;
                    }

                    if (normalizedCode == ownPartnerCode) {
                      setDialogState(() {
                        errorText =
                            'Kamu tidak dapat menggunakan kodemu sendiri.';
                      });
                      return;
                    }

                    if (normalizedCode != samplePartnerCode) {
                      setDialogState(() {
                        errorText = 'Kode pasangan tidak valid.';
                      });
                      return;
                    }

                    Navigator.pop(
                      dialogContext,
                      normalizedCode,
                    );
                  },
                  child: const Text('Hubungkan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (code == null || !mounted) return;

    await _sendConnectionRequest();
  }

  // ==========================================
  // CONNECTION MANAGEMENT
  // ==========================================

  Future<bool> _updateConnection(
    bool connected,
    bool pending,
  ) async {
    if (!mounted || isBusy) return false;

    setState(() {
      isBusy = true;
    });

    try {
      await _savePartnerStatus(connected);

      await _saveReminderSetting(
        'partnerPending',
        pending,
      );

      if (!mounted) return false;

      setState(() {
        isConnected = connected;
        isPending = pending;
      });

      return true;
    } catch (_) {
      _showPartnerMessage(
        'Koneksi gagal diperbarui.',
      );

      await _loadPartnerStatus();

      return false;
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  Future<void> _sendConnectionRequest() async {
    // TODO: Send real request through backend.

    final success = await _updateConnection(false, true);

    if (success) {
      _showPartnerMessage(
        'Permintaan koneksi simulasi berhasil dikirim.',
      );
    }
  }

  Future<void> _approvePartnerRequest() async {
    // TODO: Replace with real backend approval.

    final success = await _updateConnection(true, false);

    if (success) {
      _showPartnerMessage(
        'Simulasi koneksi pasangan berhasil!',
      );
    }
  }

  Future<void> _cancelPartnerRequest() async {
    final success = await _updateConnection(false, false);

    if (success) {
      _showPartnerMessage(
        'Permintaan koneksi dibatalkan.',
      );
    }
  }

  // ==========================================
  // CONNECTION PENDING
  // ==========================================

  Widget _buildPendingView() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: pinkLight,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.hourglass_top_rounded,
                    size: 70,
                    color: pink,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Menunggu Persetujuan',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: pinkDark,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Menunggu pasanganmu menerima '
                    'permintaan koneksi.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: pinkLight,
                  child: Icon(
                    Icons.person,
                    color: pinkDark,
                  ),
                ),
                title: Text(samplePartnerName),
                subtitle: Text('Menunggu persetujuan - Simulasi'),
                trailing: Icon(
                  Icons.schedule,
                  color: pinkDark,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: _partnerButtonStyle(),
              onPressed:
                  isBusy ? null : _approvePartnerRequest,
              child: const Text(
                'Simulasi Persetujuan Pasangan',
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: _partnerOutlineStyle(),
              onPressed:
                  isBusy ? null : _cancelPartnerRequest,
              child: const Text('Batalkan Permintaan'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Hanya simulasi. Persetujuan koneksi yang sebenarnya '
              'memerlukan integrasi dengan server.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // INCOMING PARTNER REQUEST
  // ==========================================

  Future<void> _showIncomingRequest() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: pinkLight,
        title: _dialogTitle('Permintaan Koneksi Masuk'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  size: 45,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 16),
              Text(
                samplePartnerName,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Ingin terhubung denganmu.',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              Text(
                'Hanya simulasi. Menerima permintaan ini '
                'tidak akan membagikan data pribadi yang sebenarnya.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text(
              'Tolak',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
          ElevatedButton(
            style: _partnerButtonStyle(),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Terima'),
          ),
        ],
      ),
    );

    if (!mounted || accepted == null) return;

    if (accepted) {
      await _approvePartnerRequest();
    } else {
      _showPartnerMessage('Permintaan simulasi ditolak.');
    }
  }

  // ==========================================
  // ORIGINAL CYCLE INSIGHTS
  // ==========================================

  void _showCycleInsights() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: pinkLight,
        title: const Text(
          'Informasi Siklus',
          style: TextStyle(
            color: pinkDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fase Siklus Saat Ini',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Fase Folikular',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('Hari ke-8 Siklus'),
              SizedBox(height: 12),
              LinearProgressIndicator(
                value: 0.286,
                color: pinkDark,
                backgroundColor: Colors.white,
              ),
              SizedBox(height: 20),
              Text(
                'Perkiraan Menstruasi Berikutnya',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text('Dalam 21 hari'),
              SizedBox(height: 20),
              Text(
                'Cara Mendukung Pasanganmu',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Dukung kebiasaan sehat, berkomunikasilah secara terbuka, '
                'dan luangkan waktu berkualitas bersama.',
              ),
              SizedBox(height: 16),
              Text(
                'Hanya simulasi - contoh data siklus.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: pink,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ORIGINAL DAILY SUPPORT
  // ==========================================

  void _showDailySupport() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: pinkLight,
        title: const Text(
          'Dukungan Harian',
          style: TextStyle(
            color: pinkDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Perhatian kecil dapat membawa perubahan besar.',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 20),
              Text(
                '💗 Dukungan Emosional',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text('• Dengarkan tanpa menghakimi.'),
              Text('• Hargai perasaan pasanganmu.'),
              Text('• Berikan ketenangan dan kenyamanan.'),
              SizedBox(height: 20),
              Text(
                '🌷 Dukungan Fisik',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text('• Ingatkan untuk minum air yang cukup dan beristirahat.'),
              Text('• Tawarkan kompres hangat untuk meredakan kram.'),
              Text('• Bantu pasanganmu dalam aktivitas sehari-hari.'),
              SizedBox(height: 20),
              Text(
                '💬 Komunikasi',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text('• Tanyakan apa yang dibutuhkan pasanganmu hari ini.'),
              Text('• Bersabarlah dan berkomunikasilah dengan baik.'),
              Text('• Hargai ruang pribadi dan batasan pasanganmu.'),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: pink,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SETTINGS SWITCH
  // ==========================================

  Widget _partnerSettingSwitch({
    required BuildContext dialogContext,
    required StateSetter setDialogState,
    required String title,
    required String subtitle,
    required String key,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      activeThumbColor: pinkDark,
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: (newValue) async {
        try {
          await _saveReminderSetting(key, newValue);

          if (!mounted) return;

          onChanged(newValue);

          if (dialogContext.mounted) {
            setDialogState(() {});
          }
        } catch (_) {
          _showPartnerMessage(
            'Pengaturan gagal disimpan.',
          );
        }
      },
    );
  }

  // ==========================================
  // REMINDER TIME PICKER
  // ==========================================

  Widget _reminderTimeButton({
    required BuildContext dialogContext,
    required StateSetter setDialogState,
    required String key,
    required TimeOfDay time,
    required ValueChanged<TimeOfDay> onChanged,
  }) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: pinkDark,
        side: const BorderSide(color: pink),
      ),
      icon: const Icon(Icons.access_time),
      label: Text(
        'Waktu pengingat: ${time.format(dialogContext)}',
      ),
      onPressed: () async {
        final selected = await showTimePicker(
          context: dialogContext,
          initialTime: time,
          helpText: 'Pilih Waktu Pengingat',
          cancelText: 'Batal',
          confirmText: 'Simpan',
          errorInvalidText: 'Masukkan waktu yang valid.',
          hourLabelText: 'Jam',
          minuteLabelText: 'Menit',
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: pinkDark,
                  secondary: pink,
                ),
              ),
              child: child!,
            );
          },
        );

        if (selected == null || !mounted) return;

        try {
          await _saveReminderTime(key, selected);

          if (!mounted) return;

          onChanged(selected);

          if (dialogContext.mounted) {
            setDialogState(() {});
          }

          _showPartnerMessage('Waktu pengingat berhasil disimpan.');
        } catch (_) {
          _showPartnerMessage(
            'Waktu pengingat gagal disimpan.',
          );
        }
      },
    );
  }

  // ==========================================
  // PARTNER REMINDERS
  // ==========================================

  void _showPartnerReminders() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: pinkLight,
        title: _dialogTitle('Pengingat Pasangan'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tetap terhubung dan tunjukkan perhatianmu.\n'
                    'Hanya pengaturan preferensi - notifikasi '
                    'belum dijadwalkan.',
                  ),
                  const SizedBox(height: 16),

                  // Period reminders

                  _partnerSettingSwitch(
                    dialogContext: context,
                    setDialogState: setDialogState,
                    title: 'Pengingat Menstruasi',
                    subtitle:
                        'Persiapkan diri menjelang menstruasi pasanganmu.',
                    key: 'periodReminder',
                    value: periodReminder,
                    onChanged: (value) {
                      periodReminder = value;
                    },
                  ),

                  if (periodReminder)
                    _reminderTimeButton(
                      dialogContext: context,
                      setDialogState: setDialogState,
                      key: 'period',
                      time: periodTime,
                      onChanged: (value) {
                        periodTime = value;
                      },
                    ),

                  const Divider(),

                  // Daily check-in

                  _partnerSettingSwitch(
                    dialogContext: context,
                    setDialogState: setDialogState,
                    title: 'Tanyakan Kabar Harian',
                    subtitle:
                        'Tanyakan kabar dan perasaan pasanganmu hari ini.',
                    key: 'dailyReminder',
                    value: dailyReminder,
                    onChanged: (value) {
                      dailyReminder = value;
                    },
                  ),

                  if (dailyReminder)
                    _reminderTimeButton(
                      dialogContext: context,
                      setDialogState: setDialogState,
                      key: 'daily',
                      time: dailyTime,
                      onChanged: (value) {
                        dailyTime = value;
                      },
                    ),

                  const Divider(),

                  // Wellness reminders

                  _partnerSettingSwitch(
                    dialogContext: context,
                    setDialogState: setDialogState,
                    title: 'Pengingat Kesehatan',
                    subtitle:
                        'Ingatkan untuk minum air, beristirahat, dan merawat diri.',
                    key: 'wellnessReminder',
                    value: wellnessReminder,
                    onChanged: (value) {
                      wellnessReminder = value;
                    },
                  ),

                  if (wellnessReminder)
                    _reminderTimeButton(
                      dialogContext: context,
                      setDialogState: setDialogState,
                      key: 'wellness',
                      time: wellnessTime,
                      onChanged: (value) {
                        wellnessTime = value;
                      },
                    ),
                ],
              ),
            );
          },
        ),
        actions: [
          _closeButton(dialogContext),
        ],
      ),
    );
  }

  // ==========================================
  // NOTIFICATION SETTINGS
  // ==========================================

  void _showNotificationSettings() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: pinkLight,
        title: _dialogTitle('Pengaturan Notifikasi'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Icon(
                        Icons.notifications_active_outlined,
                        size: 55,
                        color: pinkDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _partnerSettingSwitch(
                      dialogContext: context,
                      setDialogState: setDialogState,
                      title: 'Preferensi Notifikasi',
                      subtitle:
                          'Tentukan apakah kamu ingin menerima notifikasi pasangan.',
                      key: 'partnerNotifications',
                      value: notificationsEnabled,
                      onChanged: (value) {
                        notificationsEnabled = value;
                      },
                    ),
                    const Divider(),
                    _sectionTitle('Jadwal Pengingat'),
                    const SizedBox(height: 12),
                    Text(
                      periodReminder
                          ? 'Menstruasi: ${periodTime.format(context)}'
                          : 'Menstruasi: Nonaktif',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dailyReminder
                          ? 'Kabar harian: ${dailyTime.format(context)}'
                          : 'Kabar harian: Nonaktif',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      wellnessReminder
                          ? 'Kesehatan: ${wellnessTime.format(context)}'
                          : 'Kesehatan: Nonaktif',
                    ),
                    const SizedBox(height: 20),
                    _smallNote(
                      'Hanya pengaturan preferensi. Pengiriman notifikasi '
                      'secara otomatis belum aktif.',
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        actions: [
          _closeButton(dialogContext),
        ],
      ),
    );
  }

  // ==========================================
  // PRIVACY AND CONTROL
  // ==========================================

  void _showPrivacySettings() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: pinkLight,
        title: _dialogTitle('Privasi dan Kontrol'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Icon(
                        Icons.shield_outlined,
                        size: 55,
                        color: pinkDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Tubuhmu, datamu, pilihanmu.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pilih informasi yang ingin kamu '
                      'bagikan kepada pasanganmu.',
                    ),
                    const SizedBox(height: 16),
                    _partnerSettingSwitch(
                      dialogContext: context,
                      setDialogState: setDialogState,
                      title: 'Bagikan Informasi Siklus',
                      subtitle: 'Bagikan fase dan hari siklus menstruasi.',
                      key: 'partnerShareCycle',
                      value: shareCycle,
                      onChanged: (value) {
                        shareCycle = value;
                      },
                    ),
                    const Divider(),
                    _partnerSettingSwitch(
                      dialogContext: context,
                      setDialogState: setDialogState,
                      title: 'Bagikan Prediksi Menstruasi',
                      subtitle: 'Bagikan perkiraan menstruasi berikutnya.',
                      key: 'partnerSharePeriod',
                      value: sharePeriod,
                      onChanged: (value) {
                        sharePeriod = value;
                      },
                    ),
                    const Divider(),
                    _partnerSettingSwitch(
                      dialogContext: context,
                      setDialogState: setDialogState,
                      title: 'Bagikan Gejala',
                      subtitle: 'Bagikan gejala fisik yang telah dicatat.',
                      key: 'partnerShareSymptoms',
                      value: shareSymptoms,
                      onChanged: (value) {
                        shareSymptoms = value;
                      },
                    ),
                    const Divider(),
                    _partnerSettingSwitch(
                      dialogContext: context,
                      setDialogState: setDialogState,
                      title: 'Bagikan Suasana Hati',
                      subtitle: 'Bagikan catatan suasana hati harian.',
                      key: 'partnerShareMood',
                      value: shareMood,
                      onChanged: (value) {
                        shareMood = value;
                      },
                    ),
                    const SizedBox(height: 16),
                    _smallNote(
                      'Preferensi ini disimpan di perangkatmu. '
                      'Tidak ada data pribadi yang benar-benar dibagikan. '
                      'Pengaturan izin akses di server diperlukan '
                      'agar preferensi ini dapat diterapkan.',
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        actions: [
          _closeButton(dialogContext),
        ],
      ),
    );
  }

  // ==========================================
  // PARTNER PROFILE
  // ==========================================

  void _showPartnerProfile() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: pinkLight,
        title: _dialogTitle('Profil Pasangan'),
        content: const SizedBox(
          width: 350,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    size: 55,
                    color: pinkDark,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  samplePartnerName,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Terhubung - Simulasi',
                  style: TextStyle(color: pinkDark),
                ),
                SizedBox(height: 20),
                Divider(),
                ListTile(
                  leading: Icon(
                    Icons.favorite,
                    color: pinkDark,
                  ),
                  title: Text('Status Koneksi'),
                  subtitle: Text('Terhubung - Simulasi'),
                ),
                ListTile(
                  leading: Icon(
                    Icons.key,
                    color: pinkDark,
                  ),
                  title: Text('Contoh Kode Pasangan'),
                  subtitle: Text(samplePartnerCode),
                ),
                ListTile(
                  leading: Icon(
                    Icons.lock_outline,
                    color: pinkDark,
                  ),
                  title: Text('Berbagi Data'),
                  subtitle: Text('Memerlukan persetujuan pasangan.'),
                ),
                SizedBox(height: 12),
                Text(
                  'Contoh profil. Informasi pasangan yang sebenarnya '
                  'akan dimuat dari server.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          _closeButton(dialogContext),
        ],
      ),
    );
  }

  // ==========================================
  // DISCONNECT PARTNER
  // ==========================================

  Future<void> _confirmDisconnectPartner() async {
    if (isBusy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: pinkLight,
        title: _dialogTitle('Putuskan Koneksi Pasangan?'),
        content: const Text(
          'Apakah kamu yakin ingin memutuskan koneksi dengan pasanganmu? '
          'Pengaturan pengingat dan berbagi data di perangkatmu '
          'akan dinonaktifkan.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Putuskan Koneksi'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || isBusy) {
      return;
    }

    setState(() {
      isBusy = true;
    });

    try {
      // TODO: Revoke partner access through backend.

      await _saveReminderSetting(
        'partnerShareCycle',
        false,
      );

      await _saveReminderSetting(
        'partnerSharePeriod',
        false,
      );

      await _saveReminderSetting(
        'partnerShareSymptoms',
        false,
      );

      await _saveReminderSetting(
        'partnerShareMood',
        false,
      );

      await _saveReminderSetting(
        'periodReminder',
        false,
      );

      await _saveReminderSetting(
        'dailyReminder',
        false,
      );

      await _saveReminderSetting(
        'wellnessReminder',
        false,
      );

      await _saveReminderSetting(
        'partnerNotifications',
        false,
      );

      await _saveReminderSetting(
        'partnerPending',
        false,
      );

      await _savePartnerStatus(false);

      if (!mounted) return;

      setState(() {
        isConnected = false;
        isPending = false;

        periodReminder = false;
        dailyReminder = false;
        wellnessReminder = false;
        notificationsEnabled = false;

        shareCycle = false;
        sharePeriod = false;
        shareSymptoms = false;
        shareMood = false;
      });

      _showPartnerMessage(
        'Koneksi pasangan berhasil diputus.',
      );
    } catch (_) {
      _showPartnerMessage(
        'Koneksi pasangan gagal diputus.',
      );

      await _loadPartnerStatus();
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  // ==========================================
  // DASHBOARD CARD
  // ==========================================

  Widget _dashboardCard(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    Color trailingColor = pinkDark,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: pink),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(
          Icons.chevron_right,
          color: trailingColor,
        ),
        onTap: onTap,
      ),
    );
  }

  // ==========================================
  // ORIGINAL CONNECTED VIEW
  // ==========================================

  Widget _buildConnectedView() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: pinkLight,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.favorite,
                    size: 70,
                    color: pink,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Pasangan Berhasil Terhubung!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: pinkDark,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Lebih baik bersama dalam setiap langkah.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Dasbor Pasangan',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // Original features

            _dashboardCard(
              Icons.calendar_month,
              'Informasi Siklus',
              'Kenali siklus menstruasi pasanganmu.',
              _showCycleInsights,
              trailingColor: pink,
            ),

            _dashboardCard(
              Icons.favorite_border,
              'Dukungan Harian',
              'Dukung pasanganmu setiap hari.',
              _showDailySupport,
              trailingColor: pink,
            ),

            _dashboardCard(
              Icons.notifications_none,
              'Pengingat Pasangan',
              'Tetap terhubung dan dapatkan informasi terbaru.',
              _showPartnerReminders,
            ),

            // Additional features

            _dashboardCard(
              Icons.notifications_active_outlined,
              'Pengaturan Notifikasi',
              'Kelola preferensi notifikasi.',
              _showNotificationSettings,
            ),

            _dashboardCard(
              Icons.shield_outlined,
              'Privasi dan Kontrol',
              'Kelola preferensi berbagi datamu.',
              _showPrivacySettings,
            ),

            _dashboardCard(
              Icons.person_outline,
              'Profil Pasangan',
              'Lihat informasi pasanganmu.',
              _showPartnerProfile,
            ),

            const SizedBox(height: 24),

            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: pinkDark,
                side: const BorderSide(color: pink),
                padding: const EdgeInsets.all(18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed:
                  isBusy ? null : _confirmDisconnectPartner,
              child: const Text('Putuskan Koneksi Pasangan'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ORIGINAL BETTER TOGETHER VIEW
  // ==========================================

  Widget _buildDisconnectedView() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: pinkLight,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.favorite_rounded,
                    size: 80,
                    color: pink,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Lebih Baik Bersama',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: pinkDark,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Saling memahami dalam setiap siklus.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Terhubung dengan pasanganmu',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Jalani perjalanan merawat kesehatan bersama seseorang yang kamu percaya.',
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _showInvitePartner,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Undang Pasangan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: pink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: _showEnterPartnerCode,
              style: OutlinedButton.styleFrom(
                foregroundColor: pinkDark,
                side: const BorderSide(color: pink),
                padding: const EdgeInsets.all(18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Masukkan Kode Pasangan'),
            ),

            // Additional incoming request preview

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _showIncomingRequest,
              icon: const Icon(Icons.mail_outline),
              label: const Text('Simulasi Permintaan Masuk'),
              style: _partnerOutlineStyle(),
            ),

            // Original why connect section

            const SizedBox(height: 28),

            const Text(
              'Mengapa perlu terhubung?',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            _featureCard(
              Icons.calendar_month,
              'Informasi Siklus',
              'Kenali siklus menstruasi pasanganmu.',
            ),

            _featureCard(
              Icons.volunteer_activism,
              'Dukungan Harian',
              'Pelajari cara saling mendukung.',
            ),

            InkWell(
              onTap: _showPrivacySettings,
              borderRadius: BorderRadius.circular(16),
              child: _featureCard(
                Icons.shield_outlined,
                'Privasi dan Kontrol',
                'Pilih informasi yang ingin kamu bagikan.',
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Tubuhmu, datamu, pilihanmu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: pinkDark),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ORIGINAL FEATURE CARD
  // ==========================================

  Widget _featureCard(
    IconData icon,
    String title,
    String description,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: pinkLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: pinkDark,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ERROR VIEW
  // ==========================================

  Widget _buildPartnerErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: pinkDark,
            ),
            const SizedBox(height: 16),
            Text(
              loadError ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: _partnerButtonStyle(),
              onPressed: () {
                setState(() {
                  isLoading = true;
                  loadError = null;
                });

                _loadPartnerStatus();
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FA),
      appBar: AppBar(
        title: const Text('Pasangan LunaCare'),
        backgroundColor: Colors.white,
        foregroundColor: pinkDark,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: pinkDark,
                    ),
                  )
                : loadError != null
                    ? _buildPartnerErrorView()
                    : isConnected
                        ? _buildConnectedView()
                        : isPending
                            ? _buildPendingView()
                            : _buildDisconnectedView(),
          ),
          if (isBusy)
            const Positioned.fill(
              child: AbsorbPointer(
                child: ColoredBox(
                  color: Colors.black12,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: pinkDark,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
