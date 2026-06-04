import 'package:flutter/material.dart';

import 'job_posting_form_theme.dart';

class JobPostingTextField extends StatelessWidget {
  const JobPostingTextField({
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.validator,
    this.maxLines = 1,
    this.hintText,
    this.prefixIcon,
    super.key,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? Function(String?)? validator;
  final int maxLines;
  final String? hintText;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: ValueKey(label),
      initialValue: initialValue,
      onChanged: onChanged,
      validator: validator,
      maxLines: maxLines,
      style: const TextStyle(
        color: JobPostingFormTheme.foreground,
        fontSize: 14,
      ),
      cursorColor: JobPostingFormTheme.accent,
      decoration: JobPostingFormTheme.inputDecoration(
        label: label,
        hint: hintText,
        prefixIcon: prefixIcon,
      ),
    );
  }
}
