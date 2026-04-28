class WorkerProfileFormValidators {
  const WorkerProfileFormValidators._();

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Name is required.';
    }
    if (text.length < 2) {
      return 'Name is too short.';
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
