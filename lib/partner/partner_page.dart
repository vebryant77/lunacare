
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
  static const String samplePartnerName = 'Sample Partner';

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
        loadError = 'Unable to load partner settings.';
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
      throw StateError('Unable to save partner status.');
    }
  }

  Future<void> _saveReminderSetting(
    String key,
    bool value,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setBool(key, value);

    if (!saved) {
      throw StateError('Unable to save setting.');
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
      throw StateError('Unable to save reminder time.');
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
      child: const Text('Close'),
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
              title: const Text('Invite Your Partner'),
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
                      'Share this code with your partner.',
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
                        copied ? 'Copied!' : 'Copy Code',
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
                            'Unable to copy partner code.',
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Sample invitation code. Unique account '
                      'codes require backend integration.',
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
                  child: const Text('Close'),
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
                    'Enter Partner Code',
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
                      'Enter the code shared by your partner.',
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
                        hintText: 'Enter your partner code',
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
                      'Preview partner code: $samplePartnerCode',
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
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: buttonStyle,
                  onPressed: () {
                    final normalizedCode =
                        partnerCode.trim().toUpperCase();

                    if (normalizedCode.isEmpty) {
                      setDialogState(() {
                        errorText =
                            'Please enter a partner code.';
                      });
                      return;
                    }

                    if (normalizedCode == ownPartnerCode) {
                      setDialogState(() {
                        errorText =
                            'You cannot use your own code.';
                      });
                      return;
                    }

                    if (normalizedCode != samplePartnerCode) {
                      setDialogState(() {
                        errorText = 'Invalid partner code.';
                      });
                      return;
                    }

                    Navigator.pop(
                      dialogContext,
                      normalizedCode,
                    );
                  },
                  child: const Text('Connect'),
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
        'Unable to update connection.',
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
        'Preview connection request sent.',
      );
    }
  }

  Future<void> _approvePartnerRequest() async {
    // TODO: Replace with real backend approval.

    final success = await _updateConnection(true, false);

    if (success) {
      _showPartnerMessage(
        'Preview partner connected successfully!',
      );
    }
  }

  Future<void> _cancelPartnerRequest() async {
    final success = await _updateConnection(false, false);

    if (success) {
      _showPartnerMessage(
        'Connection request cancelled.',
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
                    'Connection Pending',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: pinkDark,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Waiting for your partner to accept '
                    'the connection request.',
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
                subtitle: Text('Pending approval - Preview'),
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
                'Simulate Partner Approval',
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: _partnerOutlineStyle(),
              onPressed:
                  isBusy ? null : _cancelPartnerRequest,
              child: const Text('Cancel Request'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Preview only. Real connection approval '
              'requires backend integration.',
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
        title: _dialogTitle('Incoming Partner Request'),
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
                'Would like to connect with you.',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              Text(
                'Preview only. Accepting this request '
                'does not share real personal data.',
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
              'Reject',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
          ElevatedButton(
            style: _partnerButtonStyle(),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Accept'),
          ),
        ],
      ),
    );

    if (!mounted || accepted == null) return;

    if (accepted) {
      await _approvePartnerRequest();
    } else {
      _showPartnerMessage('Preview request rejected.');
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
          'Cycle Insights',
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
                'Current Cycle Phase',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Follicular Phase',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('Cycle Day 8'),
              SizedBox(height: 12),
              LinearProgressIndicator(
                value: 0.286,
                color: pinkDark,
                backgroundColor: Colors.white,
              ),
              SizedBox(height: 20),
              Text(
                'Next Predicted Period',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text('In 21 days'),
              SizedBox(height: 20),
              Text(
                'How to Support Your Partner',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Encourage healthy habits, communicate openly, '
                'and spend quality time together.',
              ),
              SizedBox(height: 16),
              Text(
                'Preview only - sample cycle data.',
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
            child: const Text('Close'),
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
          'Daily Support',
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
                'Small actions make a big difference.',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 20),
              Text(
                '💗 Emotional Support',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text('• Listen without judgment.'),
              Text('• Respect your partner’s feelings.'),
              Text('• Offer reassurance and comfort.'),
              SizedBox(height: 20),
              Text(
                '🌷 Physical Support',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text('• Encourage hydration and enough rest.'),
              Text('• Offer a warm compress for cramps.'),
              Text('• Help with daily activities.'),
              SizedBox(height: 20),
              Text(
                '💬 Communication',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: pinkDark,
                ),
              ),
              SizedBox(height: 8),
              Text('• Ask what your partner needs today.'),
              Text('• Be patient and communicate kindly.'),
              Text('• Respect personal space and boundaries.'),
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
            child: const Text('Close'),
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
            'Unable to save setting.',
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
        'Reminder time: ${time.format(dialogContext)}',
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

          _showPartnerMessage('Reminder time saved.');
        } catch (_) {
          _showPartnerMessage(
            'Unable to save reminder time.',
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
        title: _dialogTitle('Partner Reminders'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Stay connected and show your care.\n'
                    'Preferences only - notifications '
                    'are not scheduled yet.',
                  ),
                  const SizedBox(height: 16),

                  // Period reminders

                  _partnerSettingSwitch(
                    dialogContext: context,
                    setDialogState: setDialogState,
                    title: 'Period Reminders',
                    subtitle:
                        'Prepare for your partner’s upcoming period.',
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
                    title: 'Daily Check-in',
                    subtitle:
                        'Ask how your partner is feeling today.',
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
                    title: 'Wellness Reminders',
                    subtitle:
                        'Encourage hydration, rest, and self-care.',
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
        title: _dialogTitle('Notification Settings'),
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
                      title: 'Notification Preference',
                      subtitle:
                          'Choose whether to receive partner notifications.',
                      key: 'partnerNotifications',
                      value: notificationsEnabled,
                      onChanged: (value) {
                        notificationsEnabled = value;
                      },
                    ),
                    const Divider(),
                    _sectionTitle('Reminder Schedule'),
                    const SizedBox(height: 12),
                    Text(
                      periodReminder
                          ? 'Period: ${periodTime.format(context)}'
                          : 'Period: Disabled',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dailyReminder
                          ? 'Daily: ${dailyTime.format(context)}'
                          : 'Daily: Disabled',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      wellnessReminder
                          ? 'Wellness: ${wellnessTime.format(context)}'
                          : 'Wellness: Disabled',
                    ),
                    const SizedBox(height: 20),
                    _smallNote(
                      'Preferences only. Automatic notification '
                      'delivery is not active yet.',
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
        title: _dialogTitle('Privacy & Control'),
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
                      'Your body. Your data. Your choice.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Choose which information you want '
                      'to share with your partner.',
                    ),
                    const SizedBox(height: 16),
                    _partnerSettingSwitch(
                      dialogContext: context,
                      setDialogState: setDialogState,
                      title: 'Share Cycle Information',
                      subtitle: 'Share cycle phase and cycle day.',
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
                      title: 'Share Period Prediction',
                      subtitle: 'Share upcoming period estimates.',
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
                      title: 'Share Symptoms',
                      subtitle: 'Share recorded physical symptoms.',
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
                      title: 'Share Mood',
                      subtitle: 'Share daily emotional check-ins.',
                      key: 'partnerShareMood',
                      value: shareMood,
                      onChanged: (value) {
                        shareMood = value;
                      },
                    ),
                    const SizedBox(height: 16),
                    _smallNote(
                      'These preferences are stored locally. '
                      'No real personal data is shared. '
                      'Backend authorization is required '
                      'to enforce these preferences.',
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
        title: _dialogTitle('Partner Profile'),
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
                  'Connected - Preview',
                  style: TextStyle(color: pinkDark),
                ),
                SizedBox(height: 20),
                Divider(),
                ListTile(
                  leading: Icon(
                    Icons.favorite,
                    color: pinkDark,
                  ),
                  title: Text('Connection Status'),
                  subtitle: Text('Connected - Preview'),
                ),
                ListTile(
                  leading: Icon(
                    Icons.key,
                    color: pinkDark,
                  ),
                  title: Text('Sample Partner Code'),
                  subtitle: Text(samplePartnerCode),
                ),
                ListTile(
                  leading: Icon(
                    Icons.lock_outline,
                    color: pinkDark,
                  ),
                  title: Text('Data Sharing'),
                  subtitle: Text('Requires partner consent.'),
                ),
                SizedBox(height: 12),
                Text(
                  'Sample profile. Real partner information '
                  'will be loaded from the backend.',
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
        title: _dialogTitle('Disconnect Partner?'),
        content: const Text(
          'Are you sure you want to disconnect your partner? '
          'Your local reminder and sharing preferences '
          'will be disabled.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Disconnect'),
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
        'Partner disconnected successfully.',
      );
    } catch (_) {
      _showPartnerMessage(
        'Unable to disconnect partner.',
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
                    'Partner Connected!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: pinkDark,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Better together, every step of the way.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Partner Dashboard',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // Original features

            _dashboardCard(
              Icons.calendar_month,
              'Cycle Insights',
              'Understand your partner’s cycle.',
              _showCycleInsights,
              trailingColor: pink,
            ),

            _dashboardCard(
              Icons.favorite_border,
              'Daily Support',
              'Support your partner every day.',
              _showDailySupport,
              trailingColor: pink,
            ),

            _dashboardCard(
              Icons.notifications_none,
              'Partner Reminders',
              'Stay informed and connected.',
              _showPartnerReminders,
            ),

            // Additional features

            _dashboardCard(
              Icons.notifications_active_outlined,
              'Notification Settings',
              'Manage notification preferences.',
              _showNotificationSettings,
            ),

            _dashboardCard(
              Icons.shield_outlined,
              'Privacy & Control',
              'Manage your data sharing preferences.',
              _showPrivacySettings,
            ),

            _dashboardCard(
              Icons.person_outline,
              'Partner Profile',
              'View your partner’s information.',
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
              child: const Text('Disconnect Partner'),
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
                    'Better Together',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: pinkDark,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Understand each other, one cycle at a time.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Connect with your partner',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Share your wellness journey with someone you trust.',
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _showInvitePartner,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Invite Partner'),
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
              child: const Text('Enter Partner Code'),
            ),

            // Additional incoming request preview

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _showIncomingRequest,
              icon: const Icon(Icons.mail_outline),
              label: const Text('Preview Incoming Request'),
              style: _partnerOutlineStyle(),
            ),

            // Original why connect section

            const SizedBox(height: 28),

            const Text(
              'Why connect?',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            _featureCard(
              Icons.calendar_month,
              'Cycle Insights',
              'Understand your partner’s menstrual cycle.',
            ),

            _featureCard(
              Icons.volunteer_activism,
              'Daily Support',
              'Learn how to support each other.',
            ),

            InkWell(
              onTap: _showPrivacySettings,
              borderRadius: BorderRadius.circular(16),
              child: _featureCard(
                Icons.shield_outlined,
                'Privacy & Control',
                'Choose what information you want to share.',
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Your body. Your data. Your choice.',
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
              loadError ?? 'Something went wrong.',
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
              child: const Text('Try Again'),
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
        title: const Text('LunaCare Partner'),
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
