
import 'package:flutter/material.dart';

class ProfileColors {
  ProfileColors._();

  // Primary Colors
  static const Color primary = Color(0xFFD97E9E);
  static const Color primaryDark = Color(0xFFC85F87);
  static const Color primaryLight = Color(0xFFFFEAF1);

  // Background Colors
  static const Color background = Color(0xFFFFF9FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfacePink = Color(0xFFFFF0F5);

  // Text Colors
  static const Color textDark = Color(0xFF493A42);
  static const Color textMedium = Color(0xFF76636D);
  static const Color textSoft = Color(0xFF9B8992);

  // Border & Status Colors
  static const Color border = Color(0xFFEDE3E7);
  static const Color success = Color(0xFF70A88A);
  static const Color warning = Color(0xFFE5AC68);
  static const Color error = Color(0xFFD66B79);

  // Decorative Colors
  static const Color lavender = Color(0xFFF0ECFA);
  static const Color peach = Color(0xFFFFE9DF);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFFD97E9E),
      Color(0xFFC85F87),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [
      Color(0xFFFFF9FB),
      Color(0xFFFFEEF4),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
