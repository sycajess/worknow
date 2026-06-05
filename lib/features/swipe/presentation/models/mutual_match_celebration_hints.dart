/// Preloaded display data from the swipe card / cached profile (instant overlay).
class MutualMatchCelebrationHints {
  const MutualMatchCelebrationHints({
    this.workerName,
    this.workerPhotoUrl,
    this.companyName,
    this.companyLogoUrl,
    this.jobTitle,
  });

  final String? workerName;
  final String? workerPhotoUrl;
  final String? companyName;
  final String? companyLogoUrl;
  final String? jobTitle;
}
