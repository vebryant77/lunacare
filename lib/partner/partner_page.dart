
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
        loadError = 'Tidak dapat memuat pengaturan pasangan.';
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
      throw StateError('Tidak dapat menyimpan status pasangan.');
    }
  }

  Future<void> _saveReminderSetting(
    String key,
    bool value,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setBool(key, value);

    if (!saved) {
      throw StateError('Tidak dapat menyimpan pengaturan.');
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
      throw StateError('Tidak dapat menyimpan waktu pengingat.');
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
              title: const Text('Undang Pasangan'),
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
                      'Bagikan kode ini kepada pasangan Anda.',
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
                        copied ? 'Tersalin!' : 'Salin Kode',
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
                            'Tidak dapat menyalin kode pasangan.',
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Kode undangan contoh. Kode akun unik '
                      'memerlukan integrasi backend.',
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
                      'Masukkan kode yang dibagikan oleh pasangan Anda.',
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
                        hintText: 'Masukkan kode pasangan Anda',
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
                      'Pratinjau kode pasangan: $samplePartnerCode',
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
                            'Silakan masukkan kode pasangan.';
                      });
                      return;
                    }

                    if (normalizedCode == ownPartnerCode) {
                      setDialogState(() {
                        errorText =
                            'Anda tidak dapat menggunakan kode milik sendiri.';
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
        'Tidak dapat memperbarui koneksi.',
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
        'Pratinjau: permintaan koneksi berhasil dikirim.',
      );
    }
  }

  Future<void> _approvePartnerRequest() async {
    // TODO: Replace with real backend approval.

    final success = await _updateConnection(true, false);

    if (success) {
      _showPartnerMessage(
        'Pratinjau: pasangan berhasil terhubung!',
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
                    'Menunggu Konfirmasi Koneksi',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: pinkDark,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Menunggu pasangan Anda menerima '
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
                subtitle: Text('Menunggu persetujuan - Pratinjau'),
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
                'Simulasikan Persetujuan Pasangan',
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
              'Hanya pratinjau. Persetujuan koneksi sebenarnya '
              'memerlukan integrasi backend.',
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
        title: _dialogTitle('Permintaan Koneksi dari Pasangan'),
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
                'ingin terhubung dengan Anda.',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              Text(
                'Hanya pratinjau. Menerima permintaan ini '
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
      _showPartnerMessage('Pratinjau: permintaan ditolak.');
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
                'Cara Mendukung Pasangan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Dukung kebiasaan sehat, jalin komunikasi terbuka, '
                'dan luangkan waktu berkualitas bersama.',
              ),
              SizedBox(height: 16),
              Text(
                'Hanya pratinjau - data siklus contoh.',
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
                'Hal-hal kecil dapat memberikan dampak besar.',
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
              Text('• Hargai perasaan pasangan Anda.'),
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
              Text('• Anjurkan untuk cukup minum dan beristirahat.'),
              Text('• Tawarkan kompres hangat untuk meredakan kram.'),
              Text('• Bantu dalam aktivitas sehari-hari.'),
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
              Text('• Tanyakan apa yang dibutuhkan pasangan hari ini.'),
              Text('• Bersabar dan berkomunikasilah dengan baik.'),
              Text('• Hargai ruang pribadi dan batasan masing-masing.'),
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
            'Tidak dapat menyimpan pengaturan.',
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
            'Tidak dapat menyimpan waktu pengingat.',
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
        title: _dialogTitle('Pengingat untuk Pasangan'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tetap terhubung dan tunjukkan perhatian Anda.\n'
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
                        'Bersiaplah menghadapi menstruasi pasangan Anda.',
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
                    title: 'Kabar Harian',
                    subtitle:
                        'Tanyakan bagaimana perasaan pasangan Anda hari ini.',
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
                        'Ingatkan untuk cukup minum, beristirahat, dan merawat diri.',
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
                          'Pilih apakah Anda ingin menerima notifikasi dari pasangan.',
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
                          ? 'Harian: ${dailyTime.format(context)}'
                          : 'Harian: Nonaktif',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      wellnessReminder
                          ? 'Kesehatan: ${wellnessTime.format(context)}'
                          : 'Kesehatan: Nonaktif',
                    ),
                    const SizedBox(height: 20),
                    _smallNote(
                      'Hanya pengaturan preferensi. Pengiriman notifikasi otomatis '
                      'belum aktif.',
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
        title: _dialogTitle('Privasi & Kontrol'),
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
                      'Tubuh Anda. Data Anda. Pilihan Anda.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pilih informasi yang ingin '
                      'Anda bagikan kepada pasangan.',
                    ),
                    const SizedBox(height: 16),
                    _partnerSettingSwitch(
                      dialogContext: context,
                      setDialogState: setDialogState,
                      title: 'Bagikan Informasi Siklus',
                      subtitle: 'Bagikan fase dan hari siklus.',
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
                      subtitle: 'Bagikan gejala fisik yang dicatat.',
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
                      'Preferensi ini disimpan secara lokal. '
                      'Tidak ada data pribadi sebenarnya yang dibagikan. '
                      'Otorisasi backend diperlukan '
                      'untuk menerapkan preferensi ini.',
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
                  'Terhubung - Pratinjau',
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
                  subtitle: Text('Terhubung - Pratinjau'),
                ),
                ListTile(
                  leading: Icon(
                    Icons.key,
                    color: pinkDark,
                  ),
                  title: Text('Kode Pasangan Contoh'),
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
                  'Profil contoh. Informasi pasangan yang sebenarnya '
                  'akan dimuat dari backend.',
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
          'Apakah Anda yakin ingin memutuskan koneksi dengan pasangan? '
          'Pengaturan pengingat dan berbagi data lokal Anda '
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
        'Koneksi dengan pasangan berhasil diputus.',
      );
    } catch (_) {
      _showPartnerMessage(
        'Tidak dapat memutuskan koneksi dengan pasangan.',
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
                    'Pasangan Terhubung!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: pinkDark,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Bersama lebih baik, di setiap langkah perjalanan.',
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
              'Pahami siklus menstruasi pasangan Anda.',
              _showCycleInsights,
              trailingColor: pink,
            ),

            _dashboardCard(
              Icons.favorite_border,
              'Dukungan Harian',
              'Dukung pasangan Anda setiap hari.',
              _showDailySupport,
              trailingColor: pink,
            ),

            _dashboardCard(
              Icons.notifications_none,
              'Pengingat untuk Pasangan',
              'Tetap terinformasi dan terhubung.',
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
              'Privasi & Kontrol',
              'Kelola preferensi berbagi data Anda.',
              _showPrivacySettings,
            ),

            _dashboardCard(
              Icons.person_outline,
              'Profil Pasangan',
              'Lihat informasi pasangan Anda.',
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
                    'Bersama Lebih Baik',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: pinkDark,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Saling memahami, selangkah demi selangkah dalam setiap siklus.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Hubungkan dengan pasangan Anda',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Bagikan perjalanan kesehatan Anda dengan seseorang yang Anda percaya.',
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
              label: const Text('Pratinjau Permintaan Masuk'),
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
              'Pahami siklus menstruasi pasangan Anda.',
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
                'Privasi & Kontrol',
                'Pilih informasi yang ingin Anda bagikan.',
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Tubuh Anda. Data Anda. Pilihan Anda.',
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
        title: const Text('LunaCare - Pasangan'),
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
