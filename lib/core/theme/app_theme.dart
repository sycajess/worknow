import 'package:flutter/material.dart';

import 'worknow_banani_palette.dart';
import 'worknow_spacing.dart';
import 'worknow_typography.dart';

class AppTheme {
  AppTheme._();

  // Banani design tokens (shared with onboarding/auth flows).
  static const Color background = WorkNowBananiPalette.background;
  static const Color surface = WorkNowBananiPalette.carbonCard;
  static const Color elevated = WorkNowBananiPalette.carbonBorder;

  static const Color primary = WorkNowBananiPalette.primary;
  static const Color primaryTeal = primary;
  static const Color emeraldAccent = primary;
  static const Color plumAccent = WorkNowBananiPalette.primaryEnd;

  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFFF5D73);

  static const Color textPrimary = WorkNowBananiPalette.foreground;
  static const Color textSecondary = WorkNowBananiPalette.mutedForeground;
  static const Color textMuted = WorkNowBananiPalette.mutedForeground;

  // Spacing system (generous for premium layout).
  static const double s4 = WorkNowSpacing.xs;
  static const double s8 = WorkNowSpacing.sm;
  static const double s12 = 14;
  static const double s16 = WorkNowSpacing.md;
  static const double s20 = WorkNowSpacing.screenH;
  static const double s24 = WorkNowSpacing.lg;
  static const double s32 = WorkNowSpacing.xl;

  // Corner radius system.
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;

  // Motion durations.
  static const Duration motionFast = Duration(milliseconds: 200);
  static const Duration motionStandard = Duration(milliseconds: 260);

  // Shared subtle elevations for a premium dark UI.
  static const List<BoxShadow> subtleShadow = <BoxShadow>[
    BoxShadow(color: Color(0x22000000), blurRadius: 16, offset: Offset(0, 6)),
  ];
  static const List<BoxShadow> glowShadow = subtleShadow;

  static const LinearGradient tinderAccentGradient = WorkNowBananiPalette.primaryButton;

  static const LinearGradient tinderAccentGradientAlt = WorkNowBananiPalette.primaryButton;

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: primaryTeal,
      onPrimary: Colors.white,
      secondary: primary,
      onSecondary: Colors.white,
      error: error,
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
    );

    final baseTextTheme = WorkNowTypography.apply(const TextTheme(
      displayLarge: TextStyle(
        color: textPrimary,
        fontSize: 44,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
        height: 1.1,
      ),
      displayMedium: TextStyle(
        color: textPrimary,
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.1,
      ),
      displaySmall: TextStyle(
        color: textPrimary,
        fontSize: 30,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.12,
      ),
      titleLarge: TextStyle(
        color: textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: TextStyle(
        color: textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.1,
      ),
      titleSmall: TextStyle(
        color: textSecondary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
      ),
      bodyLarge: TextStyle(
        color: textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        color: textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.45,
      ),
      bodySmall: TextStyle(
        color: textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
      ),
    ));

    return ThemeData(
      useMaterial3: true,
      fontFamily: WorkNowTypography.fontFamily,
      fontFamilyFallback: const [
        'Proxima Nova',
        'NotoSans',
        'Segoe UI Emoji',
        'Apple Color Emoji',
        'Noto Color Emoji',
      ],
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      cardColor: surface,
      dividerColor: elevated,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
      ),
      textTheme: baseTextTheme,
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: elevated),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: s16, vertical: s4),
        iconColor: textSecondary,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: elevated,
        selectedColor: primaryTeal,
        labelStyle: const TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: elevated),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WorkNowBananiPalette.input,
        hintStyle: TextStyle(color: textSecondary.withValues(alpha: 0.62)),
        labelStyle: const TextStyle(color: textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: s16,
          vertical: s16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: elevated),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryTeal, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryTeal,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          side: const BorderSide(color: elevated),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primaryTeal),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryTeal,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: textPrimary,
          backgroundColor: elevated,
          padding: const EdgeInsets.all(10),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: elevated,
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: primaryTeal.withValues(alpha: 0.45)),
        ),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        contentTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
        actionTextColor: primaryTeal,
      ),
    );
  }

  static ThemeData light() => dark();
}
