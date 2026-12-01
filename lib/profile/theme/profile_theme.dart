
import 'package:flutter/material.dart';
import 'profile_colors.dart';

class ProfileTheme {
  ProfileTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: ProfileColors.background,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: ProfileColors.primary,
        primary: ProfileColors.primary,
        surface: ProfileColors.surface,
        error: ProfileColors.error,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ProfileColors.background,
        foregroundColor: ProfileColors.textDark,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ProfileColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ProfileColors.border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ProfileColors.border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ProfileColors.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
