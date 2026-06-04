class NearbyJobItem {
  const NearbyJobItem({
    required this.jobId,
    required this.distanceKm,
    required this.distanceLabel,
  });

  final String jobId;
  final double distanceKm;
  final String distanceLabel;
}

