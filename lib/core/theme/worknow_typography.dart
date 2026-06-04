import 'package:flutter/material.dart';

import 'worknow_banani_palette.dart';

/// WorkNow typography — Proxima Nova (bundled under assets/fonts/proxima_nova/).
abstract final class WorkNowTypography {
  WorkNowTypography._();

  static const String fontFamily = 'Proxima Nova';

  static TextStyle _style({
    required double fontSize,
    required FontWeight fontWeight,
    Color color = WorkNowBananiPalette.foreground,
    double? height,
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle headingBold({
    required double fontSize,
    Color color = WorkNowBananiPalette.foreground,
    double? height,
    double? letterSpacing,
  }) =>
      _style(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle bodyMedium({
    required double fontSize,
    Color color = WorkNowBananiPalette.foreground,
    double? height,
    double? letterSpacing,
  }) =>
      _style(
        fontSize: fontSize,
        fontWeight: FontWeight.w500,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle secondaryRegular({
    required double fontSize,
    Color color = WorkNowBananiPalette.mutedForeground,
    double? height,
    double? letterSpacing,
  }) =>
      _style(
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextTheme apply(TextTheme base) {
    TextStyle map(TextStyle? style, FontWeight weight) {
      if (style == null) return TextStyle(fontFamily: fontFamily, fontWeight: weight);
      return style.copyWith(fontFamily: fontFamily, fontWeight: weight);
    }

    return base.copyWith(
      displayLarge: map(base.displayLarge, FontWeight.w700),
      displayMedium: map(base.displayMedium, FontWeight.w700),
      displaySmall: map(base.displaySmall, FontWeight.w700),
      titleLarge: map(base.titleLarge, FontWeight.w700),
      titleMedium: map(base.titleMedium, FontWeight.w500),
      titleSmall: map(base.titleSmall, FontWeight.w500),
      bodyLarge: map(base.bodyLarge, FontWeight.w500),
      bodyMedium: map(base.bodyMedium, FontWeight.w500),
      bodySmall: map(base.bodySmall, FontWeight.w400),
      labelLarge: map(base.labelLarge, FontWeight.w500),
      labelMedium: map(base.labelMedium, FontWeight.w500),
      labelSmall: map(base.labelSmall, FontWeight.w400),
    );
  }

  static String get themeFontFamily => fontFamily;
}
