
import '../models/user_profile.dart';

class ProfileService {
  UserProfile? _currentProfile;

  // Mengambil data profil yang sedang aktif
  UserProfile? get currentProfile => _currentProfile;

  // Menyimpan data profil pengguna
  void saveProfile(UserProfile profile) {
    _currentProfile = profile;
  }

  // Memperbarui data profil pengguna
  void updateProfile(UserProfile profile) {
    _currentProfile = profile;
  }

  // Memeriksa apakah profil sudah tersedia
  bool get hasProfile => _currentProfile != null;

  // Menghapus data profil dari sesi aplikasi
  void clearProfile() {
    _currentProfile = null;
  }
}
