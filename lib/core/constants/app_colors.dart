import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Light Theme Colors
  static const Color primary = Color(0xFFFF6D00); // Orange
  static const Color secondary = Color(0xFF1A237E); // Navy Blue
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Colors.white;
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFFFA000);
  static const Color gold = Color(0xFFFFD700);
  static const Color accent = Color(0xFFFFAB40);

  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color divider = Color(0xFFBDBDBD);

  // Dark Theme Colors
  static const Color darkBg = Color(0xFF1a1a1a);
  static const Color darkAccent = Color(0xFFF97316);
  static const Color darkCard = Color(0xFF2D2D2D);
  static const Color darkBorder = Color(0x1FFFFFFF); // rgba(255,255,255,0.12)
  static const Color darkTextPrimary = Colors.white;
  static const Color darkTextSecondary =
      Color(0x80FFFFFF); // rgba(255,255,255,0.5)

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF6D00), Color(0xFFFFAB40)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
