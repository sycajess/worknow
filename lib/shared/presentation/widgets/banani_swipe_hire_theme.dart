import 'package:flutter/material.dart';

import '../../../core/theme/employer_ui_theme.dart';
import '../../../core/theme/worknow_banani_palette.dart';

/// SwipeHire flow tokens — worker and employer share the pink brand accent.
abstract final class BananiSwipeHireTheme {
  static const Color background = WorkNowBananiPalette.background;
  static const Color foreground = WorkNowBananiPalette.foreground;
  static const Color border = WorkNowBananiPalette.carbonBorder;
  static const Color card = WorkNowBananiPalette.carbonCard;
  static const Color cardDark = WorkNowBananiPalette.carbonCard;
  static const Color mutedForeground = WorkNowBananiPalette.mutedForeground;

  static const Color accent = WorkNowBananiPalette.primary;
  static const Color accentForeground = WorkNowBananiPalette.foreground;

  /// Worker swipe accent (pink).
  static const Color gold = accent;
  static const Color goldForeground = accentForeground;

  /// Employer tab / swipe accent (alias — same pink as worker [gold]).
  static const Color green = EmployerUiTheme.accent;
  static const Color greenForeground = EmployerUiTheme.onAccent;

  static const double radiusXl = 24;

  /// Subtle glass panel for cards (minimal glassmorphism).
  static BoxDecoration glassPanel({double radius = 16}) {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
    );
  }
}
