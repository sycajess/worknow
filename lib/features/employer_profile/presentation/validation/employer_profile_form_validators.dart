class EmployerProfileFormValidators {
  const EmployerProfileFormValidators._();

  static String? requiredField(String? value, {required String label}) {
    if ((value?.trim() ?? '').isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Contact email is required.';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
    return ok ? null : 'Enter a valid email.';
  }
}

