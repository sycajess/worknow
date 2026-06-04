import 'package:flutter/material.dart';

/// WorkNow design tokens — near-black, white, vibrant pink accent.
abstract final class WorkNowBananiPalette {
  static const Color background = Color(0xFF0A0A0F);
  static const Color foreground = Color(0xFFFFFFFF);
  static const Color border = Color(0xFF1F212A);
  static const Color input = Color(0xFF15171E);
  static const Color primary = Color(0xFFFF416C);
  static const Color primaryEnd = Color(0xFFFF6B8B);
  static const Color muted = Color(0xFF2A2E3D);
  static const Color mutedForeground = Color(0xFF8A8F9F);
  static const Color carbonCard = Color(0xFF14161F);
  static const Color carbonBorder = Color(0xFF222531);

  /// Semantic only (e.g. shift completed) — not a brand accent.
  static const Color success = Color(0xFF22C55E);

  /// @deprecated Use [primary] — cyan removed from palette.
  static const Color accentTeal = primary;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  static const LinearGradient screenBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [background, carbonCard],
  );

  static const LinearGradient primaryButton = LinearGradient(
    colors: [primary, primaryEnd],
  );

  static const LinearGradient brandMark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryEnd],
  );

  static const LinearGradient selectedCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [carbonCard, Color(0x1AFF416C)],
  );

  static BoxDecoration cardDecoration({bool selected = false}) {
    return BoxDecoration(
      gradient: selected
          ? selectedCard
          : const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [carbonCard, background],
            ),
      borderRadius: BorderRadius.circular(radiusLg),
      border: Border.all(
        color: selected ? primary : border,
        width: selected ? 2 : 1,
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ],
    );
  }
}
