import 'package:flutter/material.dart';

import '../theme/employer_profile_form_theme.dart';

class EmployerProfileTextField extends StatefulWidget {
  const EmployerProfileTextField({
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.validator,
    this.maxLines = 1,
    this.hintText,
    super.key,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? Function(String?)? validator;
  final int maxLines;
  final String? hintText;

  @override
  State<EmployerProfileTextField> createState() =>
      _EmployerProfileTextFieldState();
}

class _EmployerProfileTextFieldState extends State<EmployerProfileTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(EmployerProfileTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue &&
        widget.initialValue != _controller.text) {
      _controller.value = _controller.value.copyWith(
        text: widget.initialValue,
        selection: TextSelection.collapsed(offset: widget.initialValue.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      onChanged: widget.onChanged,
      validator: widget.validator,
      maxLines: widget.maxLines,
      style: const TextStyle(
        color: EmployerProfileFormTheme.title,
        fontSize: 14,
        height: 1.35,
      ),
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: const TextStyle(
          color: EmployerProfileFormTheme.subtitle,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        floatingLabelStyle: const TextStyle(
          color: EmployerProfileFormTheme.accentEmerald,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        hintText: widget.hintText,
        hintStyle: TextStyle(
          color: EmployerProfileFormTheme.hint.withValues(alpha: 0.62),
        ),
        filled: true,
        fillColor: EmployerProfileFormTheme.inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: EmployerProfileFormTheme.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: EmployerProfileFormTheme.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: EmployerProfileFormTheme.inputBorderFocused,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
