class WorkerProfileFormValidators {
  const WorkerProfileFormValidators._();

  static String? firstName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'First name is required.';
    }
    if (text.length < 2) {
      return 'First name is too short.';
    }
    return null;
  }

  static String? middleName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }
    if (text.length < 2) {
      return 'Middle name is too short.';
    }
    return null;
  }

  static String? lastName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Last name is required.';
    }
    if (text.length < 2) {
      return 'Last name is too short.';
    }
    return null;
  }

  static String? availability(String? value) {
    if ((value?.trim() ?? '').isEmpty) {
      return 'Availability is required.';
    }
    return null;
  }

  static String? location(String? value) {
    if ((value?.trim() ?? '').isEmpty) {
      return 'Location is required.';
    }
    return null;
  }

  static String? commaSeparatedList(String? value, {required String label}) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return '$label is required.';
    }
    return null;
  }
}

