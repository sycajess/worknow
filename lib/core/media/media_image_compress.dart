import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../logging/app_logger.dart';
import 'media_upload_limits.dart';
import 'media_upload_rejected_exception.dart';

Future<Uint8List> compressProfilePhotoForUpload(Uint8List raw) async {
  if (raw.length > MediaUploadLimits.maxProfilePhotoRawBytes) {
    throw MediaUploadRejectedException(
      'Photo is too large (max ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxProfilePhotoRawBytes)} MB before processing).',
    );
  }

  final sw = Stopwatch()..start();
  try {
    final out = await FlutterImageCompress.compressWithList(
      raw,
      quality: MediaUploadLimits.profilePhotoCompressQuality,
      format: CompressFormat.jpeg,
    );
    sw.stop();
    final result = Uint8List.fromList(out);
    appLogger.i(
      'media_prepare profile_photo_compress ms=${sw.elapsedMilliseconds} '
      'bytesIn=${raw.length} bytesOut=${result.length}',
    );
    if (result.length > MediaUploadLimits.maxProfilePhotoUploadBytes) {
      throw MediaUploadRejectedException(
        'Photo is still too large after compression (max ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxProfilePhotoUploadBytes)} MB). Try another image.',
      );
    }
    return result;
  } catch (e, st) {
    sw.stop();
    if (e is MediaUploadRejectedException) {
      rethrow;
    }
    appLogger.e(
      'media_prepare profile_photo_compress_failed ms=${sw.elapsedMilliseconds}',
      error: e,
      stackTrace: st,
    );
    throw MediaUploadRejectedException(
      'Could not process this photo. Try a JPG or PNG under ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxProfilePhotoRawBytes)} MB.',
    );
  }
}

Future<Uint8List> compressChatImageForUpload(Uint8List raw) async {
  if (raw.length > MediaUploadLimits.maxChatImageRawBytes) {
    throw MediaUploadRejectedException(
      'Image is too large (max ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxChatImageRawBytes)} MB).',
    );
  }

  final sw = Stopwatch()..start();
  try {
    final out = await FlutterImageCompress.compressWithList(
      raw,
      quality: MediaUploadLimits.chatImageCompressQuality,
      format: CompressFormat.jpeg,
    );
    sw.stop();
    final result = Uint8List.fromList(out);
    appLogger.i(
      'media_prepare chat_image_compress ms=${sw.elapsedMilliseconds} '
      'bytesIn=${raw.length} bytesOut=${result.length}',
    );
    if (result.length > MediaUploadLimits.maxChatImageUploadBytes) {
      throw MediaUploadRejectedException(
        'Image is still too large after compression (max ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxChatImageUploadBytes)} MB). Try a smaller photo.',
      );
    }
    return result;
  } catch (e, st) {
    sw.stop();
    if (e is MediaUploadRejectedException) {
      rethrow;
    }
    appLogger.e(
      'media_prepare chat_image_compress_failed ms=${sw.elapsedMilliseconds}',
      error: e,
      stackTrace: st,
    );
    throw MediaUploadRejectedException(
      'Could not process this image. Try JPG or PNG under ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxChatImageRawBytes)} MB.',
    );
  }
}

