import 'package:flutter/material.dart';

import '../../../../core/theme/worknow_banani_palette.dart';

/// Worker profile — near-black base, pink accent, minimal glow.
abstract final class WorkerProfileDarkTheme {
  static const Color bgDeep = WorkNowBananiPalette.background;
  static const Color bgMid = WorkNowBananiPalette.carbonCard;
  static const Color bgSoft = WorkNowBananiPalette.input;

  static const Color cardSurface = WorkNowBananiPalette.carbonCard;
  static const Color cardElevated = WorkNowBananiPalette.input;

  static const Color textPrimary = WorkNowBananiPalette.foreground;
  static const Color textSecondary = Color(0xFFE2E8F0);
  static const Color textMuted = WorkNowBananiPalette.mutedForeground;
  static const Color textDim = WorkNowBananiPalette.mutedForeground;

  static const Color accentGold = WorkNowBananiPalette.primary;
  static const Color accentBlue = WorkNowBananiPalette.primary;
  static const Color accentViolet = WorkNowBananiPalette.primaryEnd;
  static const Color accentCyan = WorkNowBananiPalette.primary;
  static const Color accentEmerald = WorkNowBananiPalette.success;
  static const Color accentPink = WorkNowBananiPalette.primary;

  /// Edit / secondary actions on dark profile (neutral — not pink).
  static const Color editAction = Color(0xFFCBD5E1);
  static const Color editActionBorder = borderSubtle;
  static Color get editActionSurface => cardElevated;

  static const Color borderSubtle = WorkNowBananiPalette.carbonBorder;
  static const Color divider = WorkNowBananiPalette.border;

  static const LinearGradient pageBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgDeep, bgMid, bgSoft],
    stops: [0.0, 0.45, 1.0],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      WorkNowBananiPalette.carbonCard,
      Color(0xFF1A1218),
      WorkNowBananiPalette.primary,
    ],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient cardBorderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      WorkNowBananiPalette.primary,
      WorkNowBananiPalette.primaryEnd,
    ],
  );

  static const LinearGradient chipBorderGradient = LinearGradient(
    colors: [WorkNowBananiPalette.primary, WorkNowBananiPalette.primaryEnd],
  );

  static List<BoxShadow> cardShadow(Color glow) => [
    BoxShadow(
      color: glow.withValues(alpha: 0.1),
      blurRadius: 14,
      offset: const Offset(0, 6),
    ),
    const BoxShadow(
      color: Color(0x33000000),
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  /// Neutral skill chips on dark profile cards.
  static final List<(Color, List<Color>)> skillChipStyles = [
    (
      textSecondary,
      [
        WorkNowBananiPalette.carbonCard,
        WorkNowBananiPalette.input,
      ],
    ),
  ];

  static BoxDecoration tintedIconBox(Color accent) => BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.28),
            accent.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      );
}
