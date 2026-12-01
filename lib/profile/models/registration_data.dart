
import 'user_profile.dart';

class RegistrationData {
  String email = '';

  final Map<String, String> _data = {};

  // Menambahkan data dari setiap halaman.
  void addData(Map<String, String> newData) {
    _data.addAll(newData);
  }

  // Mengambil data berdasarkan nama field.
  String getValue(String key, {String fallback = ''}) {
    return _data[key] ?? fallback;
  }

  // Menggabungkan seluruh data menjadi UserProfile.
  UserProfile toUserProfile() {
    return UserProfile(
      fullName: getValue('fullName'),
      username: getValue('username'),
      email: email,
      birthDate: getValue('birthDate'),
      age: getValue('age'),
      height: getValue('height'),
      weight: getValue('weight'),
      maritalStatus: getValue('maritalStatus'),
      relationshipStatus: getValue('relationshipStatus'),
      sexualHistory: getValue(
        'sexualHistory',
        fallback: 'Not answered',
      ),
      lastPeriodDate: getValue('lastPeriodDate'),
      cycleLength: getValue('cycleLength'),
      periodDuration: getValue('periodDuration'),
      cycleRegularity: getValue('cycleRegularity'),
      additionalNotes: getValue('additionalNotes'),
    );
  }

  // Melihat seluruh data registrasi.
  Map<String, String> get allData {
    return {
      'email': email,
      ..._data,
    };
  }
}
