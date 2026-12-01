
class AuthService {
  String? _registeredEmail;
  String? _registeredPassword;
  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;

  String? get registeredEmail => _registeredEmail;

  // Registrasi akun
  bool register({
    required String email,
    required String password,
  }) {
    if (email.trim().isEmpty || password.isEmpty) {
      return false;
    }

    _registeredEmail = email.trim();
    _registeredPassword = password;
    _isLoggedIn = true;

    return true;
  }

  // Login akun
  bool login({
    required String email,
    required String password,
  }) {
    if (_registeredEmail == null || _registeredPassword == null) {
      return false;
    }

    if (email.trim() == _registeredEmail &&
        password == _registeredPassword) {
      _isLoggedIn = true;
      return true;
    }

    return false;
  }

  // Logout akun
  void logout() {
    _isLoggedIn = false;
  }
}
