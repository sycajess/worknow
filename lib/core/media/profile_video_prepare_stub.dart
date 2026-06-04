import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../logging/app_logger.dart';
import 'media_upload_limits.dart';
import 'media_upload_rejected_exception.dart';

/// Web / IO-less: size cap only (no native duration probe or transcode).
Future<Uint8List> prepareProfileVideoForUpload(XFile file) async {
  final sw = Stopwatch()..start();
  final bytes = await file.readAsBytes();
  sw.stop();
  appLogger.w(
    'media_prepare profile_video_stub bytes=${bytes.length} ms=${sw.elapsedMilliseconds}',
  );
  if (bytes.length > MediaUploadLimits.maxProfileVideoUploadBytes) {
    throw MediaUploadRejectedException(
      'Video must be under ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxProfileVideoUploadBytes)} MB.',
    );
  }
  return bytes;
}

