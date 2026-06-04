import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class InputField extends StatelessWidget {
  final String label;
  final String value;
  final String placeholder;
  final IconData? icon;
  final IconData? rightIcon;

  const InputField({
    super.key,
    this.label = '',
    this.value = '',
    this.placeholder = 'Enter value...',
    this.icon,
    this.rightIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label.toUpperCase(),
              style: GoogleFonts.getFont('Geist',
                  fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.mutedForeground, letterSpacing: 0.8)),
          const SizedBox(height: 6),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.input,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: AppColors.mutedForeground),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  value.isNotEmpty ? value : placeholder,
                  style: GoogleFonts.getFont('Geist',
                      fontSize: 14,
                      color: value.isNotEmpty ? AppColors.foreground : AppColors.mutedForeground),
                ),
              ),
              if (rightIcon != null) Icon(rightIcon, size: 16, color: AppColors.mutedForeground),
            ],
          ),
        ),
      ],
    );
  }
}
