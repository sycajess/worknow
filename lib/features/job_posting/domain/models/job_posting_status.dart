enum JobPostingStatus {
  active,
  archived;

  String get value => name;

  bool get isLive => this == JobPostingStatus.active;

  /// User-facing label for employer surfaces (Jobs tab, company profile).
  String get employerLabel => isLive ? 'Active' : 'Closed';

  static JobPostingStatus fromValue(String value) {
    switch (value.trim().toLowerCase()) {
      case 'archived':
      case 'closed':
      case 'inactive':
      case 'paused':
        return JobPostingStatus.archived;
      case 'active':
      case 'open':
      case 'live':
        return JobPostingStatus.active;
      default:
        return JobPostingStatus.active;
    }
  }
}

