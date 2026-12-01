
import 'package:flutter/material.dart';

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

class ProfileFlowPage extends StatefulWidget {
  final ValueChanged<UserProfile>? onCompleted;

  const ProfileFlowPage({
    super.key,
    this.onCompleted,
  });

  @override
  State<ProfileFlowPage> createState() => _ProfileFlowPageState();
}

class _ProfileFlowPageState extends State<ProfileFlowPage> {
  final AuthService _authService = AuthService();
  final ProfileService _profileService = ProfileService();
  final RegistrationData _registrationData = RegistrationData();

  String _currentPage = 'welcome';

  UserProfile? _profile;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Mengarahkan pengguna setelah berhasil login atau registrasi.
  void _goToHome(UserProfile profile) {
    if (widget.onCompleted != null) {
      widget.onCompleted!(profile);
    } else {
      setState(() {
        _profile = profile;
        _currentPage = 'dashboard';
      });
    }
  }

  // Membuka halaman Sign Up.
  void _openSignUp() {
    setState(() {
      _currentPage = 'signup';
    });
  }

  // Membuka halaman Sign In.
  void _openSignIn() {
    setState(() {
      _currentPage = 'signin';
    });
  }

  // Menyimpan akun hasil registrasi.
  void _handleSignUp(Map<String, String> data) {
    final success = _authService.register(
      email: data['email'] ?? '',
      password: data['password'] ?? '',
    );

    if (!success) {
      _showMessage('Registrasi gagal. Periksa kembali data akun.');
      return;
    }

    _registrationData.email = data['email'] ?? '';

    setState(() {
      _currentPage = 'personal';
    });
  }

  // Memeriksa login.
  void _handleLogin(Map<String, String> data) {
    final success = _authService.login(
      email: data['email'] ?? '',
      password: data['password'] ?? '',
    );

    if (!success) {
      _showMessage(
        'Login gagal. Akun belum terdaftar atau data tidak sesuai.',
      );
      return;
    }

    if (_profileService.hasProfile) {
      final profile = _profileService.currentProfile!;
      _profile = profile;
      _goToHome(profile);
    } else {
      _showMessage(
        'Data profil belum tersedia. Silakan lengkapi registrasi.',
      );
    }
  }

  // Menyimpan informasi pribadi.
  void _savePersonalInfo(Map<String, String> data) {
    _registrationData.addData(data);

    setState(() {
      _currentPage = 'relationship';
    });
  }

  // Menyimpan informasi hubungan.
  void _saveRelationship(Map<String, String> data) {
    _registrationData.addData(data);

    setState(() {
      _currentPage = 'sexual';
    });
  }

  // Menyimpan informasi kesehatan seksual.
  void _saveSexualHealth(Map<String, String> data) {
    _registrationData.addData(data);

    setState(() {
      _currentPage = 'menstrual';
    });
  }

  // Menyelesaikan registrasi dan langsung masuk ke halaman utama.
  void _finishRegistration(Map<String, String> data) {
    _registrationData.addData(data);

    final profile = _registrationData.toUserProfile();

    _profileService.saveProfile(profile);
    _profile = profile;

    _goToHome(profile);
  }

  // Membuka halaman edit profil.
  void _openEditProfile() {
    if (_profile == null) return;

    setState(() {
      _currentPage = 'edit';
    });
  }

  // Menyimpan perubahan profil.
  void _saveEditedProfile(UserProfile updatedProfile) {
    _profileService.updateProfile(updatedProfile);

    setState(() {
      _profile = updatedProfile;
      _currentPage = 'dashboard';
    });
  }

  // Membuka pengaturan akun.
  void _openSettings() {
    setState(() {
      _currentPage = 'settings';
    });
  }

  // Logout.
  void _logout() {
    _authService.logout();
    _profileService.clearProfile();

    setState(() {
      _profile = null;
      _currentPage = 'welcome';
    });
  }

  @override
  Widget build(BuildContext context) {
    switch (_currentPage) {
      case 'welcome':
        return WelcomePage(
          onSignUp: _openSignUp,
          onSignIn: _openSignIn,
        );

      case 'signup':
        return SignUpPage(
          onContinue: _handleSignUp,
          onSignIn: _openSignIn,
        );

      case 'signin':
        return SignInPage(
          onLogin: _handleLogin,
          onSignUp: _openSignUp,
        );

      case 'personal':
        return PersonalInfoPage(
          onContinue: _savePersonalInfo,
        );

      case 'relationship':
        return RelationshipPage(
          onContinue: _saveRelationship,
        );

      case 'sexual':
        return SexualHealthPage(
          onContinue: _saveSexualHealth,
        );

      case 'menstrual':
        return MenstrualInfoPage(
          onContinue: _finishRegistration,
        );

      case 'dashboard':
        return ProfileDashboardPage(
          profile: _profile!,
          onEditProfile: _openEditProfile,
          onSettings: _openSettings,
        );

      case 'edit':
        return EditProfilePage(
          profile: _profile!,
          onSave: _saveEditedProfile,
        );

      case 'settings':
        return AccountSettingsPage(
          email: _profile?.email ?? '',
          onLogout: _logout,
        );

      default:
        return WelcomePage(
          onSignUp: _openSignUp,
          onSignIn: _openSignIn,
        );
    }
  }
}
