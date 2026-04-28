import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color secondaryBlue = Color(0xFFDBEAFE);
  static const Color backgroundSoft = Color(0xFFF8FAFC);
  static const Color accentGreen = Color(0xFF22C55E);

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: primaryBlue,
      onPrimary: Colors.white,
      secondary: secondaryBlue,
      onSecondary: Color(0xFF0F172A),
      error: Color(0xFFB00020),
      onError: Colors.white,
      surface: backgroundSoft,
      onSurface: Color(0xFF0F172A),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: backgroundSoft,
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundSoft,
        foregroundColor: Color(0xFF0F172A),
        elevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: secondaryBlue,
        selectedColor: accentGreen,
        labelStyle: const TextStyle(
          color: Color(0xFF0F172A),
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
