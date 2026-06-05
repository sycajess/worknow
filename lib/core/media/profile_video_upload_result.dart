class ProfileVideoUploadResult {
  const ProfileVideoUploadResult({
    required this.videoUrl,
    this.posterUrl,
  });

  final String videoUrl;
  final String? posterUrl;
}
