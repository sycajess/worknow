import 'package:flutter/material.dart';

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
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
