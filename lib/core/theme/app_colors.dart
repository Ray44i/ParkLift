import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFF070B12);
  static const Color background2 = Color(0xFF0D1320);

  static const Color surface = Color(0xFF111827);
  static const Color surfaceSoft = Color(0xFF172033);

  static const Color primary = Color(0xFF00E5A8);
  static const Color secondary = Color(0xFF00B4FF);

  static const Color emergency = Color(0xFFFF4D4F);
  static const Color warning = Color(0xFFFFC857);

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF9CA3AF);

  static const Color border = Color(0xFF263244);

  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      primary,
      secondary,
    ],
  );

  static BoxShadow softGlow = BoxShadow(
    color: primary.withOpacity(0.25),
    blurRadius: 24,
    spreadRadius: 1,
  );
}