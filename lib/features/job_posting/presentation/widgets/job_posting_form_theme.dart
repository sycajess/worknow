import 'package:flutter/material.dart';

import '../../../../core/theme/employer_ui_theme.dart';
import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../shared/presentation/widgets/banani_swipe_hire_theme.dart';

/// Employer job form — pink accent on near-black (SwipeHire).
abstract final class JobPostingFormTheme {
  static const Color background = BananiSwipeHireTheme.background;
  static const Color foreground = BananiSwipeHireTheme.foreground;
  static const Color muted = BananiSwipeHireTheme.mutedForeground;
  static const Color card = BananiSwipeHireTheme.card;
  static const Color border = BananiSwipeHireTheme.border;
  static const Color input = WorkNowBananiPalette.input;
  static const Color accent = EmployerUiTheme.accent;
  static const Color accentFg = EmployerUiTheme.onAccent;

  static const LinearGradient heroGradient = EmployerUiTheme.primaryButton;

  static const LinearGradient primaryButton = EmployerUiTheme.primaryButton;

  static BoxDecoration sectionCardDecoration = BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: border),
    boxShadow: const [
      BoxShadow(
        color: Color(0x22000000),
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ],
  );

  static InputDecoration inputDecoration({
    required String label,
    String? hint,
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: muted,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      hintText: hint,
      hintStyle: TextStyle(
        color: muted.withValues(alpha: 0.62),
        fontSize: 13,
      ),
      prefixIcon: prefixIcon == null
          ? null
          : Icon(prefixIcon, color: muted, size: 20),
      filled: true,
      fillColor: input,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFF87171)),
      ),
    );
  }
}
