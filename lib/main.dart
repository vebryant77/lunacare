import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

import 'calendar_page.dart';
import 'mood_page.dart';
import 'statistics_page.dart';
import 'artikel/artikel_page.dart' as artikel;
import 'services/period_repository.dart';
import 'profile/profile_flow_page.dart';
import 'profile/models/user_profile.dart';
import 'profile/profile_dashboard_page.dart';
import 'profile/edit_profile_page.dart';
import 'profile/account_settings_page.dart';
import 'partner/partner_page.dart';
import 'late_periode_page.dart';
import 'notification_page.dart';

// ======================================================
// MAIN — GLOBAL THEME
// ======================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final firebaseApp = await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint(
    'Firebase berhasil diinisialisasi: ${firebaseApp.options.projectId}',
  );

  await ThemeController.instance.loadTheme();
  runApp(const LunaCareApp());
}

class LunaCareApp extends StatelessWidget {
  const LunaCareApp({super.key});

  // Bypass hanya tersedia pada debug build.
  static const bool bypassLogin =
      kDebugMode && bool.fromEnvironment('BYPASS_LOGIN', defaultValue: false);

  @override
  Widget build(BuildContext context) {
    final controller = ThemeController.instance;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) => MaterialApp(
        title: 'LunaCare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: controller.themeMode,
        home: bypassLogin
            ? const HomePage()
            : ProfileFlowPage(
                homeBuilder: (profile, onLogout, onProfileUpdated) => HomePage(
                  profile: profile,
                  onLogout: onLogout,
                  onProfileUpdated: onProfileUpdated,
                ),
              ),
      ),
    );
  }
}

// ======================================================
// LOGIN DEMO
// ======================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  InputDecoration inputStyle(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
    );
  }

  void login() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.nightlight_round,
                    size: 56,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'LunaCare',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Smart Menstrual & Wellness Tracker',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 43),
                  Text(
                    'Selamat Datang',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Masuk untuk melanjutkan ke LunaCare.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'Email',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: inputStyle(
                      'Masukkan email',
                      Icons.email_outlined,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Password',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration:
                        inputStyle(
                          'Masukkan password',
                          Icons.lock_outline,
                        ).copyWith(
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      onPressed: login,
                      style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(context)
                            .colorScheme
                            .onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Masuk'),
                    ),
                  ),
                  const SizedBox(height: 23),
                  Text(
                    'Login masih menggunakan mode demo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// HOME PAGE
// ======================================================

class HomePage extends StatefulWidget {
  final UserProfile? profile;
  final VoidCallback? onLogout;
  final Future<void> Function(UserProfile)? onProfileUpdated;

  const HomePage({
    super.key,
    this.profile,
    this.onLogout,
    this.onProfileUpdated,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final repository = PeriodRepository.instance;

  UserProfile? _profile;
  List<PeriodEntry> periods = [];

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    loadMenstrualHistory();
  }

  Future<void> loadMenstrualHistory() async {
    try {
      final data = await repository.getPeriods();

      if (!mounted) return;

      setState(() {
        periods = data;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat riwayat menstruasi: $error')),
      );
    }
  }

  PeriodEntry? get latestPeriod {
    if (periods.isEmpty) return null;
    return periods.last;
  }

  DateTime? get periodStart => latestPeriod?.startDate;
  DateTime? get periodEnd => latestPeriod?.endDate;
  int? get periodDuration => latestPeriod?.duration;

  int? get cycleDay {
    if (periodStart == null) return null;

    final difference = DateUtils.dateOnly(DateTime.now())
        .difference(DateUtils.dateOnly(periodStart!))
        .inDays;

    if (difference < 0) return null;

    return difference + 1;
  }

  int? get averageCycleLength {
    if (periods.length < 2) return null;

    int totalDays = 0;
    int totalCycles = 0;

    for (int i = 1; i < periods.length; i++) {
      final difference = periods[i].startDate
          .difference(periods[i - 1].startDate)
          .inDays;

      if (difference > 0) {
        totalDays += difference;
        totalCycles++;
      }
    }

    if (totalCycles == 0) return null;

    return (totalDays / totalCycles).round();
  }

  DateTime? get nextPeriod {
    final start = periodStart;
    final average = averageCycleLength;

    if (start == null || average == null) {
      return null;
    }

    return DateUtils.dateOnly(start).add(Duration(days: average));
  }

  String formatDate(DateTime date) {
    return formatPeriodDate(date);
  }

  Future<void> openCalendar() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const CalendarPage()),
    );

    if (!mounted) return;

    await loadMenstrualHistory();
  }

  void openPartner() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PartnerPage()),
    );
  }

  void openLatePeriod() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => LatePeriodPage(
          initialPeriodStart: periodStart,
          initialCycleLength: averageCycleLength,
        ),
      ),
    );
  }

  void openMood() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MoodPage()),
    );
  }

  void openStatistics() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StatisticsPage()),
    );
  }

  Future<void> openNotifications() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const NotificationPage()),
    );
    if (mounted) await loadMenstrualHistory();
  }

  void openProfile() {
    if (_profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data profil belum tersedia.')),
      );
      return;
    }

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (profileContext, refreshDashboard) => ProfileDashboardPage(
            profile: _profile!,
            onEditProfile: () {
              Navigator.of(profileContext).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => EditProfilePage(
                    profile: _profile!,
                    onSave: (updatedProfile) async {
                      final save = widget.onProfileUpdated;
                      if (save == null) {
                        throw StateError('Penyimpanan profil belum tersedia.');
                      }
                      await save(updatedProfile);
                      if (!mounted) return;
                      setState(() => _profile = updatedProfile);
                      if (profileContext.mounted) {
                        refreshDashboard(() {});
                      }
                    },
                  ),
                ),
              );
            },
            onSettings: () {
              Navigator.of(profileContext).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => AccountSettingsPage(
                    email: _profile?.email ?? '',
                    onLogout: () => widget.onLogout?.call(),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HomeHeader(
              onProfileTap: openProfile,
              onNotificationTap: openNotifications,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GreetingSection(fullName: _profile?.fullName ?? ''),
                    const SizedBox(height: 23),
                    CycleStatusCard(
                      cycleDay: cycleDay,
                      periodStart: periodStart,
                      nextPeriod: nextPeriod,
                      formatDate: formatDate,
                    ),
                    const SizedBox(height: 27),
                    MainMenuSection(
                      onCalendarTap: openCalendar,
                      onMoodTap: openMood,
                      onPartnerTap: openPartner,
                      onLatePeriodTap: openLatePeriod,
                    ),
                    const SizedBox(height: 28),
                    HomeCalendarSection(
                      periodStart: periodStart,
                      periodEnd: periodEnd,
                    ),
                    const SizedBox(height: 26),
                    SummarySection(
                      latestPeriod: latestPeriod,
                      nextPeriod: nextPeriod,
                      formatDate: formatDate,
                    ),
                    const SizedBox(height: 30),
                    const ArtikelHomeSection(),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: BottomNavigation(
                onCalendarTap: openCalendar,
                onStatisticsTap: openStatistics,
                onProfileTap: openProfile,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// HEADER
// ======================================================

class HomeHeader extends StatelessWidget {
  final VoidCallback onProfileTap;
  final VoidCallback onNotificationTap;

  const HomeHeader({
    super.key,
    required this.onProfileTap,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: Row(
        children: [
          // Tampilkan simbol dari bagian atas logo lengkap.
          // ClipRect mencegah tulisan di gambar tampil dua kali.
          ClipRect(
            child: Align(
              alignment: const Alignment(0, -0.45),
              widthFactor: 0.60,
              heightFactor: 0.56,
              child: Image.asset(
                'assets/images/logo/lunacare_logo.webp',
                width: 60,
                height: 60,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              'LunaCare',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: onNotificationTap,
            icon: Icon(
              Icons.notifications_none_outlined,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          PopupMenuButton<ThemeMode>(
            tooltip: 'Tampilan aplikasi',
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            initialValue: ThemeController.instance.themeMode,
            onSelected: (mode) async {
              try {
                await ThemeController.instance.setThemeMode(mode);
              } catch (_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Gagal menyimpan pilihan tema.'),
                  ),
                );
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: ThemeMode.light, child: Text('Mode Terang')),
              PopupMenuItem(value: ThemeMode.dark, child: Text('Mode Gelap')),
              PopupMenuItem(
                value: ThemeMode.system,
                child: Text('Ikuti Sistem'),
              ),
            ],
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onProfileTap,
            borderRadius: BorderRadius.circular(30),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              child: Icon(
                Icons.person_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// GREETING
// ======================================================

class GreetingSection extends StatelessWidget {
  final String fullName;

  const GreetingSection({super.key, required this.fullName});

  @override
  Widget build(BuildContext context) {
    final name = fullName.trim();
    final firstName = name.isEmpty ? 'User' : name.split(RegExp(r'\s+')).first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Halo, $firstName!',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Pantau siklus dan kondisi tubuhmu hari ini.',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

// ======================================================
// STATUS SIKLUS
// ======================================================

class CycleStatusCard extends StatelessWidget {
  final int? cycleDay;
  final DateTime? periodStart;
  final DateTime? nextPeriod;
  final String Function(DateTime) formatDate;

  const CycleStatusCard({
    super.key,
    required this.cycleDay,
    required this.periodStart,
    required this.nextPeriod,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkPrimaryContainer
            : AppColors.primaryDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 67,
            height: 67,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.spa_outlined,
              color: Colors.white,
              size: 35,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Status Siklus',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                const SizedBox(height: 5),
                Text(
                  cycleDay == null ? 'Belum ada data' : 'Hari ke-$cycleDay',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                if (periodStart == null)
                  const Text(
                    'Catat menstruasi untuk mulai memantau siklus.',
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  )
                else ...[
                  Text(
                    'Haid terakhir: ${formatDate(periodStart!)}',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nextPeriod == null
                        ? 'Prediksi tersedia setelah minimal dua catatan.'
                        : 'Perkiraan berikutnya: ${formatDate(nextPeriod!)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// MENU UTAMA
// ======================================================

class MainMenuSection extends StatelessWidget {
  final VoidCallback onCalendarTap;
  final VoidCallback onMoodTap;
  final VoidCallback onPartnerTap;
  final VoidCallback onLatePeriodTap;

  const MainMenuSection({
    super.key,
    required this.onCalendarTap,
    required this.onMoodTap,
    required this.onPartnerTap,
    required this.onLatePeriodTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Menu Utama',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 13),
        LayoutBuilder(
          builder: (context, constraints) {
            final useTwoColumns =
                constraints.maxWidth < 320 ||
                (constraints.maxWidth < 560 &&
                    MediaQuery.textScalerOf(context).scale(12) > 14);
            final compact = !useTwoColumns && constraints.maxWidth < 500;
            final gap = compact ? 8.0 : 12.0;

            final cards = <Widget>[
              HomeMenuCard(
                icon: Icons.calendar_month_outlined,
                label: 'Catat Menstruasi',
                onTap: onCalendarTap,
                compact: compact,
              ),
              HomeMenuCard(
                icon: Icons.mood_outlined,
                label: 'Catat Suasana Hati',
                onTap: onMoodTap,
                compact: compact,
              ),
              HomeMenuCard(
                icon: Icons.favorite_border,
                label: 'Pasangan',
                onTap: onPartnerTap,
                compact: compact,
              ),
              HomeMenuCard(
                icon: Icons.event_available_outlined,
                label: compact ? 'Tes Terlambat' : 'Tes Keterlambatan',
                onTap: onLatePeriodTap,
                compact: compact,
              ),
            ];

            Widget menuRow(List<Widget> items) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    if (i > 0) SizedBox(width: gap),
                    Expanded(child: items[i]),
                  ],
                ],
              );
            }

            if (useTwoColumns) {
              return Column(
                children: [
                  menuRow(cards.sublist(0, 2)),
                  SizedBox(height: gap),
                  menuRow(cards.sublist(2, 4)),
                ],
              );
            }

            return menuRow(cards);
          },
        ),
      ],
    );
  }
}

class HomeMenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool compact;

  const HomeMenuCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = compact ? 11.0 : 12.0;
    final lineHeight = MediaQuery.textScalerOf(context).scale(fontSize) * 1.25;
    final labelHeight = lineHeight * 3;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 118),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 5 : 12,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: labelHeight,
                child: Center(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: fontSize,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// KALENDER MINI DI BERANDA
// ======================================================

class HomeCalendarSection extends StatelessWidget {
  final DateTime? periodStart;
  final DateTime? periodEnd;

  const HomeCalendarSection({
    super.key,
    required this.periodStart,
    required this.periodEnd,
  });

  bool isPeriod(DateTime date) {
    if (periodStart == null) return false;

    final start = DateUtils.dateOnly(periodStart!);
    final end = DateUtils.dateOnly(periodEnd ?? periodStart!);
    final day = DateUtils.dateOnly(date);

    return !day.isBefore(start) && !day.isAfter(end);
  }

  @override
  Widget build(BuildContext context) {
    final shown = periodStart ?? DateTime.now();
    final first = DateTime(shown.year, shown.month, 1);
    final days = DateTime(shown.year, shown.month + 1, 0).day;
    final blankDays = first.weekday - 1;

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Kalender Siklus',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${months[shown.month - 1]} ${shown.year}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              CalendarDay('Sen'),
              CalendarDay('Sel'),
              CalendarDay('Rab'),
              CalendarDay('Kam'),
              CalendarDay('Jum'),
              CalendarDay('Sab'),
              CalendarDay('Min'),
            ],
          ),
          const SizedBox(height: 9),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: blankDays + days,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              if (index < blankDays) {
                return const SizedBox.shrink();
              }

              final day = index - blankDays + 1;
              final date = DateTime(shown.year, shown.month, day);
              final highlighted = isPeriod(date);
              final today = DateUtils.isSameDay(date, DateTime.now());

              return Center(
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: highlighted
                        ? Theme.of(context).colorScheme.primary
                        : today
                        ? Theme.of(context).colorScheme.secondaryContainer
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color: highlighted
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.onSurface,
                      fontSize: 11,
                      fontWeight: highlighted || today
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class CalendarDay extends StatelessWidget {
  final String label;

  const CalendarDay(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}

// ======================================================
// RINGKASAN HOMEPAGE
// ======================================================

class SummarySection extends StatelessWidget {
  final PeriodEntry? latestPeriod;
  final DateTime? nextPeriod;
  final String Function(DateTime) formatDate;

  const SummarySection({
    super.key,
    required this.latestPeriod,
    required this.nextPeriod,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    String periodDescription = 'Belum ada catatan menstruasi.';

    if (latestPeriod != null) {
      periodDescription = 'Mulai: ${formatDate(latestPeriod!.startDate)}';

      if (latestPeriod!.duration != null) {
        periodDescription += '\nDurasi: ${latestPeriod!.duration} hari';
      } else {
        periodDescription += '\nTanggal selesai belum dicatat.';
      }
    }

    final nextDescription = nextPeriod == null
        ? 'Belum cukup riwayat untuk membuat perkiraan berdasarkan siklus.'
        : '${formatDate(nextPeriod!)}\n'
              'Perkiraan berdasarkan rata-rata panjang siklus sebelumnya.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SimpleInfoBox(
          icon: Icons.history,
          title: 'Menstruasi Terakhir',
          text: periodDescription,
        ),
        const SizedBox(height: 10),
        SimpleInfoBox(
          icon: Icons.event_outlined,
          title: 'Perkiraan Berikutnya',
          text: nextDescription,
        ),
      ],
    );
  }
}

class SimpleInfoBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const SimpleInfoBox({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  text,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// ARTIKEL HOMEPAGE
// ======================================================

class ArtikelHomeSection extends StatelessWidget {
  const ArtikelHomeSection({super.key});

  void openAllArticles(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const artikel.ArtikelPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Artikel',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () => openAllArticles(context),
              child: Text(
                'Lihat Semua',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        artikel.ArtikelFeed(
          builder: (context, latestArticles) {
            if (latestArticles.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Belum ada artikel terbit.'),
              );
            }
            return Column(
              children: latestArticles
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 13),
                      child: ArtikelHomeCard(artikelData: item),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class ArtikelHomeCard extends StatelessWidget {
  final artikel.Artikel artikelData;

  const ArtikelHomeCard({super.key, required this.artikelData});

  void openArticle(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => artikel.DetailArtikelPage(artikel: artikelData),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: () => openArticle(context),
        borderRadius: BorderRadius.circular(13),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar mengikuti data masing-masing artikel.
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(13),
                ),
                child: artikel.GambarArtikel(
                  gambar: artikelData.gambar,
                  height: 140,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artikelData.kategori,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      artikelData.judul,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// BOTTOM NAVIGATION
// ======================================================

class BottomNavigation extends StatelessWidget {
  final VoidCallback onCalendarTap;
  final VoidCallback onStatisticsTap;
  final VoidCallback onProfileTap;

  const BottomNavigation({
    super.key,
    required this.onCalendarTap,
    required this.onStatisticsTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 9, 8, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: BottomNavItem(
              icon: Icons.home_rounded,
              label: 'Beranda',
              active: true,
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onCalendarTap,
              child: const BottomNavItem(
                icon: Icons.calendar_month_outlined,
                label: 'Kalender',
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onStatisticsTap,
              child: const BottomNavItem(
                icon: Icons.bar_chart_outlined,
                label: 'Statistik',
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onProfileTap,
              child: const BottomNavItem(
                icon: Icons.person_outline,
                label: 'Profil',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const BottomNavItem({
    super.key,
    required this.icon,
    required this.label,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: active
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurfaceVariant,
            size: 21,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: active
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 10,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
