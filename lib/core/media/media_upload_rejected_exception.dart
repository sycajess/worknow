/// User-facing validation failure before/during upload preparation.
class MediaUploadRejectedException implements Exception {
  MediaUploadRejectedException(this.message);

  final String message;

  @override
  String toString() => message;
}

