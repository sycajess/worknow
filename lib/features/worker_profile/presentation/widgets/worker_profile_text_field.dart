import 'package:flutter/material.dart';

import '../theme/worker_profile_summary_theme.dart';

class WorkerProfileTextField extends StatelessWidget {
  const WorkerProfileTextField({
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.hintText,
    this.validator,
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final String initialValue;
  final String? hintText;
  final String? Function(String?)? validator;
  final ValueChanged<String> onChanged;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: ValueKey(label),
      initialValue: initialValue,
      validator: validator,
      maxLines: maxLines,
      onChanged: onChanged,
      style: const TextStyle(color: WorkerProfileDarkTheme.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        labelStyle: const TextStyle(color: WorkerProfileDarkTheme.textMuted),
        hintStyle: TextStyle(
          color: WorkerProfileDarkTheme.textDim.withValues(alpha: 0.62),
        ),
        filled: true,
        fillColor: WorkerProfileDarkTheme.cardElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: WorkerProfileDarkTheme.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: WorkerProfileDarkTheme.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: WorkerProfileDarkTheme.accentBlue,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
