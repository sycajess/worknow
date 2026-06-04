class SwipeProfileCardItem {
  const SwipeProfileCardItem({
    required this.id,
    required this.title,
    required this.role,
    required this.payLabel,
    required this.distanceLabel,
    required this.availabilityLabel,
    required this.skillsLabel,
    this.bio,
    this.companyName,
    this.imageUrl,
    this.companyLogoUrl,
    this.ratingLabel,
    this.ratingCount = 0,
    this.subjectUid,
    this.isVerified = false,
    this.identityBadge,
    this.visaStatus,
    this.isReadyNow = false,
    this.readyNowExpiresAtEpochMs,
  });

  final String id;
  final String title;
  final String role;
  final String payLabel;
  final String distanceLabel;
  final String availabilityLabel;
  final String skillsLabel;
  final String? bio;
  final String? companyName;
  final String? imageUrl;
  final String? companyLogoUrl;
  final String? ratingLabel;
  final int ratingCount;
  /// UID of the user being rated for this card (worker uid for worker cards,
  /// employer uid for job cards). Used to look up reviews on demand.
  final String? subjectUid;
  final bool isVerified;
  final String? identityBadge;
  final String? visaStatus;
  final bool isReadyNow;
  final int? readyNowExpiresAtEpochMs;
}

/// How to label [SwipeProfileCardItem.isReadyNow] on swipe cards.
enum SwipeReadyNowBadge {
  /// Worker discover: job is actively hiring.
  jobHiring,
  /// Employer discover: worker toggled Ready Now.
  workerAvailable,
}

