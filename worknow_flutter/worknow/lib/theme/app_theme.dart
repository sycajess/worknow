import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const background = Color(0xFF0D0E12);
  static const foreground = Color(0xFFFFFFFF);
  static const border = Color(0xFF1F212A);
  static const input = Color(0xFF15171E);
  static const primary = Color(0xFFFF416C);
  static const primaryForeground = Color(0xFFFFFFFF);
  static const secondary = Color(0xFF1A2035);
  static const secondaryForeground = Color(0xFFFF416C);
  static const muted = Color(0xFF2A2E3D);
  static const mutedForeground = Color(0xFF8A8F9F);
  static const carbonCard = Color(0xFF14161F);
  static const carbonBorder = Color(0xFF222531);
  static const accentTeal = Color(0xFF00F0FF);
  static const accentOrange = Color(0xFFFF7B00);

  // Derived
  static Color primary10 = primary.withOpacity(0.10);
  static Color primary20 = primary.withOpacity(0.20);
  static Color primary30 = primary.withOpacity(0.30);
  static Color teal10 = accentTeal.withOpacity(0.10);
  static Color teal20 = accentTeal.withOpacity(0.20);
  static Color white5 = Colors.white.withOpacity(0.05);
  static Color white10 = Colors.white.withOpacity(0.10);
  static Color white20 = Colors.white.withOpacity(0.20);
  static Color white40 = Colors.white.withOpacity(0.40);

  static const primaryGradient = LinearGradient(
    colors: [Color(0xFFFF416C), Color(0xFFFF6B8B)],
  );
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF416C), Color(0xFF00F0FF)],
  );
}

class AppTextStyles {
  static TextStyle heading(double size, {FontWeight weight = FontWeight.w900, Color color = AppColors.foreground}) {
    return GoogleFonts.getFont('Geist', fontSize: size, fontWeight: weight, color: color, height: 1.1);
  }

  static TextStyle body(double size, {FontWeight weight = FontWeight.w400, Color color = AppColors.foreground}) {
    return GoogleFonts.getFont('Geist', fontSize: size, fontWeight: weight, color: color);
  }

  static TextStyle label = GoogleFonts.getFont('Geist',
      fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.mutedForeground, letterSpacing: 1.0);
}

ThemeData appTheme() {
  return ThemeData(
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      surface: AppColors.background,
      primary: AppColors.primary,
    ),
    textTheme: GoogleFonts.getTextTheme('Geist'),
    useMaterial3: true,
  );
}
