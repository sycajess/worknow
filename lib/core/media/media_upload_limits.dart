/// Tunable thresholds for client-side media uploads (profile + chat).
///
/// Adjust quality first for bandwidth; tighten byte caps if Storage costs spike.
abstract final class MediaUploadLimits {
  /// JPEG/WebP recompression quality (1–100) for profile gallery picks.
  static const int profilePhotoCompressQuality = 82;

  /// JPEG quality for chat image attachments after [FilePicker].
  static const int chatImageCompressQuality = 76;

  /// Max chat document (PDF/DOC/TXT) upload size.
  static const int maxChatDocumentBytes = 15 * 1024 * 1024;

  /// Reject gallery picks larger than this before decode/compress (OOM guard).
  static const int maxChatImageRawBytes = 35 * 1024 * 1024;

  /// Target max size after compression for chat images.
  static const int maxChatImageUploadBytes = 12 * 1024 * 1024;

  /// Max raw profile photo size before compression.
  static const int maxProfilePhotoRawBytes = 25 * 1024 * 1024;

  /// Max profile photo size after compression (upload payload).
  static const int maxProfilePhotoUploadBytes = 10 * 1024 * 1024;

  /// Hard cap on source video file before compression (mobile path).
  static const int maxProfileVideoRawBytes = 500 * 1024 * 1024;

  /// Max profile video duration (matches native metadata: milliseconds).
  static const int maxProfileVideoDurationMs = 3 * 60 * 1000;

  /// Max compressed profile video upload size.
  static const int maxProfileVideoUploadBytes = 80 * 1024 * 1024;

  static String formatMegabytes(int bytes) {
    if (bytes <= 0) {
      return '0';
    }
    final mb = bytes / (1024 * 1024);
    return mb >= 10 ? mb.toStringAsFixed(0) : mb.toStringAsFixed(1);
  }
}

