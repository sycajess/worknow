import '../../domain/validation/auth_validation_rules.dart';

class AuthFormValidators {
  const AuthFormValidators._();

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Email is required.';
    }
    if (!AuthValidationRules.emailPattern.hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Password is required.';
    }
    if (password.length < AuthValidationRules.minPasswordLength) {
      return 'Password must be at least ${AuthValidationRules.minPasswordLength} characters.';
    }
    if (password.length > AuthValidationRules.maxPasswordLength) {
      return 'Password is too long.';
    }
    return null;
  }
}

