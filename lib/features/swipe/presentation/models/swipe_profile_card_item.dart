class SwipeProfileCardItem {
  const SwipeProfileCardItem({
    required this.id,
    required this.title,
    required this.role,
    required this.payLabel,
    required this.distanceLabel,
    required this.availabilityLabel,
    required this.skillsLabel,
    this.ratingLabel,
    this.isVerified = false,
    this.identityBadge,
  });

  final String id;
  final String title;
  final String role;
  final String payLabel;
  final String distanceLabel;
  final String availabilityLabel;
  final String skillsLabel;
  final String? ratingLabel;
  final bool isVerified;
  final String? identityBadge;
}
