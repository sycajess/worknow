import 'package:flutter/material.dart';

import 'worknow_banani_palette.dart';

/// Employer-facing UI tokens — pink brand accent on near-black surfaces.
abstract final class EmployerUiTheme {
  /// Primary employer accent (matches WorkNow pink).
  static const Color accent = WorkNowBananiPalette.primary;

  /// Softer pink for gradients and secondary emphasis.
  static const Color accentMuted = WorkNowBananiPalette.primaryEnd;

  /// Text and icons on accent-filled controls.
  static const Color onAccent = WorkNowBananiPalette.foreground;

  static const LinearGradient primaryButton = WorkNowBananiPalette.primaryButton;

  static const LinearGradient cardRing = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x33FF416C),
      Color(0x14FF6B8B),
    ],
  );

  /// Edit affordances — slate on light cards, teal on dark headers.
  static const Color editAction = Color(0xFF64748B);
  static const Color editActionOnDark = Color(0xFF5EEAD4);
}
