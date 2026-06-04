class JobPostingFormValidators {
  const JobPostingFormValidators._();

  static String? requiredField(String? value, {required String label}) {
    if ((value?.trim() ?? '').isEmpty) {
      return '$label is required.';
    }
    return null;
  }
}

