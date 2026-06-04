enum AppUserRole {
  worker,
  employer,
  admin;

  static AppUserRole fromValue(String value) {
    switch (value) {
      case 'worker':
        return AppUserRole.worker;
      case 'employer':
        return AppUserRole.employer;
      case 'admin':
        return AppUserRole.admin;
      default:
        throw ArgumentError('Unsupported role value: $value');
    }
  }

  String get value => name;
}
