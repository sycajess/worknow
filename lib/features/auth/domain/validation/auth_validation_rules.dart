class AuthValidationRules {
  const AuthValidationRules._();

  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 64;
  static const int minNameLength = 2;
  static const int maxNameLength = 60;

  static const Set<String> allowedRoleValues = {
    'worker',
    'employer',
  };

  static final RegExp emailPattern = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
}

