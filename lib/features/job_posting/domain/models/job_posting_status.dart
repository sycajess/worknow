enum JobPostingStatus {
  active,
  archived;

  String get value => name;

  static JobPostingStatus fromValue(String value) {
    switch (value) {
      case 'archived':
        return JobPostingStatus.archived;
      case 'active':
      default:
        return JobPostingStatus.active;
    }
  }
}
