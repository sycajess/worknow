import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

enum ButtonVariant { primary, secondary, outline, ghost }

class AppButton extends StatelessWidget {
  final String label;
  final ButtonVariant variant;
  final IconData? iconLeft;
  final IconData? iconRight;
  final VoidCallback? onPressed;
  final EdgeInsets? padding;

  const AppButton({
    super.key,
    required this.label,
    this.variant = ButtonVariant.primary,
    this.iconLeft,
    this.iconRight,
    this.onPressed,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (iconLeft != null) ...[Icon(iconLeft, size: 16, color: _iconColor()), const SizedBox(width: 8)],
        Text(label, style: GoogleFonts.getFont('Geist', fontSize: 14, fontWeight: FontWeight.w700, color: _textColor())),
        if (iconRight != null) ...[const SizedBox(width: 8), Icon(iconRight, size: 16, color: _iconColor())],
      ],
    );

    if (variant == ButtonVariant.primary) {
      return GestureDetector(
        onTap: onPressed,
        child: Container(
          width: double.infinity,
          padding: padding ?? const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.20), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Center(child: content),
        ),
      );
    }

    BoxDecoration decoration;
    switch (variant) {
      case ButtonVariant.secondary:
        decoration = BoxDecoration(
          color: AppColors.muted,
          border: Border.all(color: AppColors.carbonBorder),
          borderRadius: BorderRadius.circular(10),
        );
      case ButtonVariant.outline:
        decoration = BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: AppColors.muted),
          borderRadius: BorderRadius.circular(10),
        );
      case ButtonVariant.ghost:
        decoration = const BoxDecoration();
      default:
        decoration = BoxDecoration(borderRadius: BorderRadius.circular(10));
    }

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: padding ?? const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: decoration,
        child: Center(child: content),
      ),
    );
  }

  Color _textColor() {
    switch (variant) {
      case ButtonVariant.primary:
        return Colors.white;
      case ButtonVariant.ghost:
        return AppColors.mutedForeground;
      default:
        return AppColors.foreground;
    }
  }

  Color _iconColor() => _textColor();
}
