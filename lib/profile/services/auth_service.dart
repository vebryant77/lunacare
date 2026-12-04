
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ======================================================
  // PENGGUNA AKTIF
  // ======================================================

  User? get currentUser => _auth.currentUser;

  String? get currentUserId => _auth.currentUser?.uid;

  bool get isLoggedIn => _auth.currentUser != null;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ======================================================
  // REGISTER
  // ======================================================

  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // ======================================================
  // LOGIN
  // ======================================================

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // ======================================================
  // LOGOUT
  // ======================================================

  Future<void> logout() async {
    await _auth.signOut();
  }

  // ======================================================
  // RESET PASSWORD
  // ======================================================

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  // ======================================================
  // VERIFIKASI EMAIL
  // ======================================================

  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;

    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  // ======================================================
  // PESAN ERROR
  // ======================================================

  String getErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Alamat email sudah digunakan.';

      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'weak-password':
        return 'Kata sandi terlalu lemah.';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi tidak sesuai.';

      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';

      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';

      case 'network-request-failed':
        return 'Koneksi internet bermasalah.';

      case 'operation-not-allowed':
        return 'Metode autentikasi belum diaktifkan.';

      default:
        return 'Terjadi kesalahan autentikasi. Silakan coba lagi.';
    }
  }
}
