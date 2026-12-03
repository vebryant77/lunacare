
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  static final ThemeController instance = ThemeController._();

  ThemeController._();

  static const String _themeKey = 'lunacare_theme_mode';

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  // ==========================================
  // LOAD SAVED THEME
  // ==========================================

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();

    final savedTheme = prefs.getString(_themeKey);

    switch (savedTheme) {
      case 'light':
        _themeMode = ThemeMode.light;
        break;

      case 'dark':
        _themeMode = ThemeMode.dark;
        break;

      default:
        _themeMode = ThemeMode.system;
    }

    notifyListeners();
  }

  // ==========================================
  // CHANGE THEME
  // ==========================================

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setString(
      _themeKey,
      mode.name,
    );

    if (!saved) {
      throw StateError('Gagal menyimpan pengaturan tema.');
    }

    _themeMode = mode;
    notifyListeners();
  }
}
