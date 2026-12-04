import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/registration_data.dart';
import 'models/user_profile.dart';
import 'services/auth_service.dart';
import 'services/profile_service.dart';
import 'welcome_page.dart';
import 'sign_up_page.dart';
import 'sign_in_page.dart';
import 'personal_info_page.dart';
import 'relationship_page.dart';
import 'sexual_health_page.dart';
import 'menstrual_info_page.dart';
import 'profile_dashboard_page.dart';
import 'edit_profile_page.dart';
import 'account_settings_page.dart';

typedef ProfileHomeBuilder = Widget Function(
  UserProfile profile,
  VoidCallback onLogout,
  Future<void> Function(UserProfile) onProfileUpdated,
);

class ProfileFlowPage extends StatefulWidget {
  final ValueChanged<UserProfile>? onCompleted;
  final ProfileHomeBuilder? homeBuilder;

  const ProfileFlowPage({super.key, this.onCompleted, this.homeBuilder});

  @override
  State<ProfileFlowPage> createState() => _ProfileFlowPageState();
}

class _ProfileFlowPageState extends State<ProfileFlowPage> {
  final AuthService _authService = AuthService.instance;
  final ProfileService _profileService = ProfileService();
  RegistrationData _registrationData = RegistrationData();
  String _currentPage = 'loading';
  UserProfile? _profile;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _restoreSession();
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _setPage(String page) {
    if (mounted) setState(() => _currentPage = page);
  }

  String _errorMessage(Object error) {
    if (error is FirebaseAuthException) {
      return _authService.getErrorMessage(error);
    }
    return 'Data belum berhasil diproses. Periksa koneksi dan coba lagi.';
  }

  Future<void> _runBusy(Future<void> Function() operation) async {
    if (!mounted || _busy) return;
    setState(() => _busy = true);
    try {
      await operation();
    } catch (error) {
      _showMessage(_errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreSession() => _runBusy(() async {
    try {
      final user = await _authService.authStateChanges.first;
      if (!mounted) return;
      if (user == null) {
        _setPage('welcome');
      } else {
        await _loadSignedInProfile();
      }
    } catch (error) {
      _setPage('retry');
      rethrow;
    }
  });

  Future<void> _loadSignedInProfile() async {
    final user = _authService.currentUser;
    if (user == null) {
      _setPage('welcome');
      return;
    }
    try {
      final profile = await _profileService.loadProfile();
      if (!mounted) return;
      if (profile != null) {
        _goToHome(profile);
      } else {
        // Akun Auth sudah ada, tetapi onboarding belum selesai.
        _registrationData = RegistrationData()..email = user.email ?? '';
        _setPage('personal');
      }
    } catch (error) {
      _setPage('retry');
      rethrow;
    }
  }

  void _goToHome(UserProfile profile) {
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _currentPage = 'dashboard';
    });
    if (widget.homeBuilder == null) widget.onCompleted?.call(profile);
  }

  Future<void> _handleSignUp(Map<String, String> data) => _runBusy(() async {
    final credential = await _authService.register(
      email: data['email'] ?? '',
      password: data['password'] ?? '',
    );
    if (!mounted) return;
    final user = credential.user;
    if (user == null) throw StateError('Akun tidak tersedia.');
    _registrationData = RegistrationData()..email = user.email ?? '';
    _profileService.clearProfile();
    _setPage('personal');
  });

  Future<void> _handleLogin(Map<String, String> data) => _runBusy(() async {
    await _authService.login(
      email: data['email'] ?? '',
      password: data['password'] ?? '',
    );
    if (mounted) await _loadSignedInProfile();
  });

  void _savePersonalInfo(Map<String, String> data) {
    if (_busy) return;
    _registrationData.addData(data);
    _setPage('relationship');
  }

  void _saveRelationship(Map<String, String> data) {
    if (_busy) return;
    _registrationData.addData(data);
    _setPage('sexual');
  }

  void _saveSexualHealth(Map<String, String> data) {
    if (_busy) return;
    _registrationData.addData(data);
    _setPage('menstrual');
  }

  Future<void> _finishRegistration(Map<String, String> data) =>
      _runBusy(() async {
    _registrationData.addData(data);
    final profile = _registrationData.toUserProfile();
    await _profileService.saveProfile(profile);
    if (mounted) _goToHome(_profileService.currentProfile ?? profile);
  });

  Future<void> _saveEditedProfile(UserProfile profile) async {
    await _profileService.updateProfile(profile);
    if (mounted) {
      setState(() => _profile = _profileService.currentProfile ?? profile);
    }
  }

  Future<void> _logout() => _runBusy(() async {
    await _authService.logout();
    _profileService.clearProfile();
    _registrationData = RegistrationData();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() {
      _profile = null;
      _currentPage = 'welcome';
    });
  });

  Widget _standaloneDashboard() => ProfileDashboardPage(
    profile: _profile!,
    onEditProfile: () {
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => EditProfilePage(
          profile: _profile!, onSave: _saveEditedProfile,
        ),
      ));
    },
    onSettings: () {
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => AccountSettingsPage(
          email: _profile!.email, onLogout: _logout,
        ),
      ));
    },
  );

  Widget _buildPage(String page) {
    switch (page) {
      case 'loading':
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case 'retry':
        return Scaffold(body: SafeArea(child: Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Profil belum berhasil dimuat.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: _restoreSession, child: const Text('Coba lagi')),
            TextButton(onPressed: _logout, child: const Text('Keluar akun')),
          ]),
        ))));
      case 'onboardingStart':
        return Scaffold(body: SafeArea(child: Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Lengkapi profil untuk melanjutkan.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => _setPage('personal'), child: const Text('Lanjutkan onboarding')),
            TextButton(onPressed: _logout, child: const Text('Keluar akun')),
          ]),
        ))));
      case 'signup':
        return SignUpPage(onContinue: _handleSignUp, onSignIn: () => _setPage('signin'));
      case 'signin':
        return SignInPage(onLogin: _handleLogin, onSignUp: () => _setPage('signup'));
      case 'personal':
        return PersonalInfoPage(onContinue: _savePersonalInfo);
      case 'relationship':
        return RelationshipPage(onContinue: _saveRelationship);
      case 'sexual':
        return SexualHealthPage(onContinue: _saveSexualHealth);
      case 'menstrual':
        return MenstrualInfoPage(onContinue: _finishRegistration);
      case 'dashboard':
        return widget.homeBuilder?.call(_profile!, _logout, _saveEditedProfile) ??
            _standaloneDashboard();
      default:
        return WelcomePage(onSignUp: () => _setPage('signup'), onSignIn: () => _setPage('signin'));
    }
  }

  Widget _buildFlow() {
    const onboarding = ['onboardingStart', 'personal', 'relationship', 'sexual', 'menstrual'];
    final index = onboarding.indexOf(_currentPage);
    final isGuest = ['welcome', 'signup', 'signin'].contains(_currentPage);
    if (index < 0 && !isGuest) return _buildPage(_currentPage);

    // Halaman onboarding lama menggunakan Navigator.pop untuk tombol kembali.
    // Navigator lokal menyediakan riwayat halaman tanpa menutup aplikasi.
    final names = isGuest
        ? ['welcome', if (_currentPage != 'welcome') _currentPage]
        : onboarding.take(index + 1).toList();
    return Navigator(
      key: ValueKey(isGuest ? 'guest-flow' : 'onboarding-flow'),
      pages: [
        for (final name in names)
          MaterialPage<void>(
            key: ValueKey(name), name: name, child: _buildPage(name),
          ),
      ],
      onDidRemovePage: (page) {
        // Penghapusan karena perpindahan state tidak perlu mengubah state lagi.
        if (!mounted || _currentPage != page.name || names.length < 2) return;
        _setPage(names[names.length - 2]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      _buildFlow(),
      if (_busy && _currentPage != 'loading') ...[
        const ModalBarrier(dismissible: false, color: Colors.black26),
        const Center(child: CircularProgressIndicator()),
      ],
    ]);
  }
}
