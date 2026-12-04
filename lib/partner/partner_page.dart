import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'partner_service.dart';
import 'partner_sharing_service.dart';
import 'partner_sharing_page.dart';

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

  String? loadError;

  PartnerService? _service;
  PartnerLink? _link;
  StreamSubscription<User?>? _authSubscription;
  bool _sessionChanged = false;
  String get ownPartnerCode => _link?.code ?? '';
  bool get _isOwner => _link?.creator == _service?.uid;

  // Warna mengikuti tema aktif LunaCare.
  ColorScheme get _scheme => Theme.of(context).colorScheme;
  Color get pink => _scheme.primary;
  Color get pinkDark => _scheme.primary;
  Color get pinkLight => _scheme.secondaryContainer;
  Color get _surface => _scheme.surface;
  Color get _background => Theme.of(context).scaffoldBackgroundColor;
  Color get _onPrimary => _scheme.onPrimary;
  Color get _muted => _scheme.onSurfaceVariant;

  TimeOfDay periodTime =
      const TimeOfDay(hour: 8, minute: 0);

  TimeOfDay dailyTime =
      const TimeOfDay(hour: 19, minute: 0);

  TimeOfDay wellnessTime =
      const TimeOfDay(hour: 12, minute: 0);

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) _service = PartnerService(uid);
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted || user?.uid == uid) return;
      setState(() {
        _sessionChanged = true;
        _link = null;
        isConnected = false;
        isPending = false;
        isLoading = false;
        loadError = 'Sesi berubah. Silakan buka ulang halaman pasangan.';
      });
    });
    _loadPartnerStatus();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  PartnerService get _backend {
    if (_sessionChanged || _service == null) {
      throw StateError('Silakan masuk kembali.');
    }
    _service!.checkSession();
    return _service!;
  }

  Future<void> _loadPartnerStatus() async {
    if (!mounted || _sessionChanged) return;
    setState(() {
      isLoading = true;
      loadError = null;
      _link = null;
      isConnected = false;
      isPending = false;
    });
    try {
      final service = _backend;
      final link = await service.load();
      final settings = link?.status == 'connected'
          ? await service.loadSettings(link!) : <String, dynamic>{};
      service.checkSession();
      if (!mounted || _sessionChanged) return;
      setState(() {
        _link = link;
        isConnected = link?.status == 'connected';
        isPending = link != null && !isConnected;
        periodReminder = settings['periodReminder'] == true;
        dailyReminder = settings['dailyReminder'] == true;
        wellnessReminder = settings['wellnessReminder'] == true;
        notificationsEnabled = settings['partnerNotifications'] == true;
        periodTime = _readReminderTime(settings, 'period', 8);
        dailyTime = _readReminderTime(settings, 'daily', 19);
        wellnessTime = _readReminderTime(settings, 'wellness', 12);
        isLoading = false;
      });
    } catch (_) {
      if (!mounted || _sessionChanged) return;
      setState(() {
        isLoading = false;
        loadError = 'Tidak dapat memuat koneksi. Periksa login, internet dan Firestore Rules.';
      });
    }
  }

  PartnerLink _connectedLink() {
    final link = _link;
    if (link == null || !isConnected) throw StateError('Belum terhubung.');
    return link;
  }

  Future<void> _saveReminderSetting(String key, bool value) async {
    await _backend.saveSettings(_connectedLink(), {key: value});
  }

  TimeOfDay _readReminderTime(Map<String, dynamic> prefs, String key, int defaultHour) {
    final hour = prefs['${key}Hour'];
    final minute = prefs['${key}Minute'];
    return TimeOfDay(
      hour: (hour is int ? hour : defaultHour).clamp(0, 23).toInt(),
      minute: (minute is int ? minute : 0).clamp(0, 59).toInt(),
    );
  }

  Future<void> _saveReminderTime(String key, TimeOfDay time) async {
    await _backend.saveSettings(_connectedLink(), {
      '${key}Hour': time.hour, '${key}Minute': time.minute,
    });
  }

  Future<bool> _perform(Future<void> Function() operation, String success) async {
    if (!mounted || isBusy || isLoading || _sessionChanged) return false;
    setState(() => isBusy = true);
    try {
      await operation();
      if (!mounted || _sessionChanged) return false;
      await _loadPartnerStatus();
      if (!mounted || _sessionChanged) return false;
      _showPartnerMessage(loadError == null ? success :
          'Perubahan tersimpan, tetapi status belum dapat dimuat. Coba muat ulang.');
      return loadError == null;
    } catch (error) {
      if (mounted && !_sessionChanged) {
        _showPartnerMessage(error is StateError
            ? error.message.toString()
            : 'Operasi gagal. Kode mungkin tidak valid, sudah dipakai, atau koneksi bermasalah.');
        await _loadPartnerStatus();
      }
      return false;
    } finally {
      if (mounted) setState(() => isBusy = false);
    }
  }

  Future<void> _createInvite() async {
    final success = await _perform(() => _backend.createInvite(), 'Kode undangan dibuat.');
    if (success && mounted && _link?.status == 'open') _showInvitePartner();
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
      foregroundColor: _onPrimary,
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
      side: BorderSide(color: pink),
      padding: const EdgeInsets.all(18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  Widget _dialogTitle(String title) {
    return Text(
      title,
      style: TextStyle(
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
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: pinkDark,
      ),
    );
  }

  Widget _smallNote(String message) {
    return Text(
      message,
      style: TextStyle(
        fontSize: 12,
        color: _muted,
      ),
    );
  }

  // ==========================================
  // INVITE PARTNER AND COPY CODE
  // ==========================================

  void _showInvitePartner() {
    if (_sessionChanged || _link?.status != 'open' || !_isOwner) return;
    final code = ownPartnerCode;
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
                    Icon(
                      Icons.favorite,
                      color: pink,
                      size: 50,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Salin kode pribadi ini dan kirim hanya kepada pasangan yang Anda percaya.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    SelectableText(
                      code,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: pinkDark,
                        letterSpacing: 1,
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
                          _backend.checkSession();
                          await Clipboard.setData(
                            ClipboardData(
                              text: code,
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
                    Text(
                      'Berlaku 24 jam sejak dibuat. Satu kali permintaan. Koneksi tetap membutuhkan persetujuan Anda.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: _muted,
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
      foregroundColor: _onPrimary,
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
              backgroundColor: _surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Column(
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
                        prefixIcon: Icon(
                          Icons.favorite_border,
                          color: pink,
                        ),
                        filled: true,
                        fillColor: _surface,
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: pink),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                          borderSide: BorderSide(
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
                    Text(
                      'Tempel kode 32 karakter dari pasangan.',
                      style: TextStyle(
                        fontSize: 12,
                        color: _muted,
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

                    if (!RegExp(r'^[0-9A-F]{32}$').hasMatch(normalizedCode)) {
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

    await _perform(() => _backend.requestConnection(code), 'Permintaan dikirim. Tunggu persetujuan pemilik kode.');
  }

  // ==========================================
  // CONNECTION MANAGEMENT
  // ==========================================

  Future<void> _respond(bool accept) async {
    final link = _link;
    if (link == null) return;
    await _perform(() => _backend.respond(link, accept: accept),
        accept ? 'Pasangan berhasil terhubung.' : 'Permintaan ditolak.');
  }

  Future<void> _cancelPartnerRequest() async {
    final link = _link;
    if (link == null) return;
    await _perform(() => _backend.close(link), 'Undangan atau permintaan ditutup.');
  }

  Widget _buildPendingView() {
    final link = _link!;
    final open = link.status == 'open';
    final incoming = !open && _isOwner;
    return Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: ListView(padding: const EdgeInsets.all(20), children: [
        Container(padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(color: pinkLight, borderRadius: BorderRadius.circular(24)),
          child: Column(children: [
            Icon(Icons.hourglass_top_rounded, size: 70, color: pink),
            const SizedBox(height: 16),
            Text(open ? 'Undangan Siap Dibagikan' : incoming
                ? 'Permintaan Koneksi Masuk' : 'Menunggu Konfirmasi Koneksi',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: pinkDark)),
            const SizedBox(height: 12),
            Text(open ? 'Bagikan kode secara pribadi, lalu muat ulang halaman.' : incoming
                ? 'Seseorang menggunakan kode Anda. Pastikan melalui komunikasi langsung bahwa orang tersebut adalah pasangan Anda sebelum menerima.'
                : 'Hanya pemilik undangan yang dapat menyetujui permintaan Anda.',
                textAlign: TextAlign.center),
          ])),
        const SizedBox(height: 18),
        if (open) ...[
          ElevatedButton.icon(style: _partnerButtonStyle(), onPressed: _showInvitePartner,
              icon: const Icon(Icons.copy), label: const Text('Lihat / Salin Kode')),
          const SizedBox(height: 12),
        ],
        if (incoming) ...[
          ElevatedButton(style: _partnerButtonStyle(), onPressed: () => _respond(true),
              child: const Text('Terima Permintaan')),
          const SizedBox(height: 12),
          OutlinedButton(style: _partnerOutlineStyle(), onPressed: () => _respond(false),
              child: const Text('Tolak Permintaan')),
          const SizedBox(height: 12),
        ] else ...[
          OutlinedButton(style: _partnerOutlineStyle(), onPressed: _cancelPartnerRequest,
              child: Text(open ? 'Batalkan Undangan' : 'Batalkan Permintaan')),
          const SizedBox(height: 12),
        ],
        OutlinedButton.icon(style: _partnerOutlineStyle(), onPressed: _loadPartnerStatus,
          icon: const Icon(Icons.refresh), label: const Text('Muat Ulang Status')),
        const SizedBox(height: 16),
        _smallNote('Undangan dan permintaan kedaluwarsa 24 jam sejak kode dibuat. '
            'Menerima koneksi tidak memberi akses ke data kesehatan pribadi.'),
      ]),
    ));
  }

  void _openSharing({bool edit = false, bool profileOnly = false}) {
    if (_sessionChanged || !isConnected || isBusy || isLoading) {
      _showPartnerMessage('Hubungkan akun pasangan terlebih dahulu.');
      return;
    }
    final sharing = PartnerSharingService(_backend, _connectedLink());
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => edit
        ? PartnerSharingPage(service: sharing)
        : PartnerSharedPage(service: sharing, profileOnly: profileOnly)));
  }

  void _showCycleInsights() => _openSharing();

  // ==========================================
  // ORIGINAL DAILY SUPPORT
  // ==========================================

  void _showDailySupport() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _surface,
        title: Text(
          'Dukungan Harian',
          style: TextStyle(
            color: pinkDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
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
              foregroundColor: _onPrimary,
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
        side: BorderSide(color: pink),
      ),
      icon: const Icon(Icons.access_time),
      label: Text(
        'Waktu pengingat: ${time.format(dialogContext)}',
      ),
      onPressed: () async {
        final selected = await showTimePicker(
          context: dialogContext,
          initialTime: time,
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
        backgroundColor: _surface,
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
                        'Preferensi pribadi; belum menggunakan data siklus pasangan.',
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
        backgroundColor: _surface,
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
                    Center(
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
                          'Simpan preferensi pribadi. Notifikasi belum dikirim.',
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

  void _showPrivacySettings() => _openSharing(edit: true);

  void _showPartnerProfile() => _openSharing(profileOnly: true);

  Future<void> _confirmDisconnectPartner() async {
    if (isBusy) return;
    final link = _link;
    if (link == null) return;
    final confirmed = await showDialog<bool>(context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _surface,
        title: _dialogTitle('Putuskan Koneksi Pasangan?'),
        content: const Text('Koneksi akan ditutup untuk kedua akun. '
            'Akses ringkasan lama akan dihentikan untuk kedua akun.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Putuskan Koneksi')),
        ],
      ));
    if (confirmed != true || !mounted) return;
    await _perform(() => _backend.close(link), 'Koneksi dengan pasangan diputus.');
  }

  // ==========================================
  // DASHBOARD CARD
  // ==========================================

  Widget _dashboardCard(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    Color? trailingColor,
  }) {
    return Card(
      color: _surface,
      child: ListTile(
        leading: Icon(icon, color: pink),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(
          Icons.chevron_right,
          color: trailingColor ?? pinkDark,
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
              child: Column(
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
              'Lihat ringkasan yang dibagikan pasangan.',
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
              'Pilih, perbarui, atau cabut izin berbagi data.',
              _showPrivacySettings,
            ),

            _dashboardCard(
              Icons.person_outline,
              'Profil Pasangan',
              'Lihat nama yang dibagikan pasangan.',
              _showPartnerProfile,
            ),

            const SizedBox(height: 24),

            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: pinkDark,
                side: BorderSide(color: pink),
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
              child: Column(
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
              onPressed: _createInvite,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Undang Pasangan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: pink,
                foregroundColor: _onPrimary,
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
                side: BorderSide(color: pink),
                padding: const EdgeInsets.all(18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Masukkan Kode Pasangan'),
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
              'Lihat ringkasan yang dibagikan pasangan.',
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
                'Data kesehatan tetap privat.',
              ),
            ),

            const SizedBox(height: 24),

            Text(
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
      color: _surface,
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
            Icon(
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
              onPressed: _sessionChanged ? null : () {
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
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('LunaCare - Pasangan'),
        backgroundColor: _surface,
        foregroundColor: pinkDark,
        elevation: 0,
        actions: [IconButton(
          tooltip: 'Muat ulang status',
          onPressed: isBusy || isLoading || _sessionChanged ? null : _loadPartnerStatus,
          icon: const Icon(Icons.refresh),
        )],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: isLoading
                ? Center(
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
            Positioned.fill(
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