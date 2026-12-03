
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  // ==========================================
  // LIGHT THEME
  // ==========================================

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryDark,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primaryDark,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primaryLight,
      onPrimaryContainer: AppColors.textDark,
      secondary: AppColors.primaryDark,
      secondaryContainer: AppColors.primaryLight,
      onSecondaryContainer: AppColors.textDark,
      surface: AppColors.surface,
      surfaceContainerLow: AppColors.surface,
      onSurface: AppColors.textDark,
      onSurfaceVariant: AppColors.textSoft,
      outlineVariant: AppColors.border,
      error: AppColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      cardColor: AppColors.surface,
      dividerColor: AppColors.border,
    );
  }

  // ==========================================
  // DARK THEME
  // ==========================================

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.darkPrimary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkBackground,
      primaryContainer: AppColors.darkPrimaryContainer,
      onPrimaryContainer: AppColors.darkText,
      secondary: AppColors.darkPrimary,
      secondaryContainer: AppColors.darkSecondary,
      onSecondaryContainer: AppColors.darkText,
      surface: AppColors.darkSurface,
      surfaceContainerLow: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkTextSoft,
      outlineVariant: AppColors.darkBorder,
      error: AppColors.darkError,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      cardColor: AppColors.darkSurface,
      dividerColor: AppColors.darkBorder,
    );
  }
}
