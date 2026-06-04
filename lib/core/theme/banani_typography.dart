import 'package:flutter/material.dart';

import 'worknow_banani_palette.dart';
import 'worknow_typography.dart';

/// Banani marketing / landing typography — Proxima Nova.
abstract final class BananiTypography {
  static TextStyle geist({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: WorkNowTypography.fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// `text-4xl font-black` — WorkNow title on MobileLandingSwipe.
  static TextStyle mobileLandingTitle() {
    return geist(
      fontSize: 44,
      fontWeight: FontWeight.w800,
      color: WorkNowBananiPalette.foreground,
      letterSpacing: -0.5,
      height: 1,
    );
  }

  /// `text-xs text-primary font-bold uppercase tracking-wider`.
  static TextStyle mobileLandingTagline() {
    return geist(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: WorkNowBananiPalette.primary,
      letterSpacing: 1.2,
      height: 1.2,
    );
  }

  /// Swipe pill label — `text-xs font-extrabold uppercase tracking-widest`.
  static TextStyle swipeTrackLabel({double opacity = 0.4}) {
    return geist(
      fontSize: 12,
      fontWeight: FontWeight.w800,
      color: Colors.white.withValues(alpha: opacity),
      letterSpacing: 1.5,
      height: 1,
    );
  }
}
