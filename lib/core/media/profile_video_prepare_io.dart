import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:video_compress/video_compress.dart';

import '../logging/app_logger.dart';
import 'media_upload_limits.dart';
import 'media_upload_rejected_exception.dart';

Future<Uint8List> prepareProfileVideoForUpload(XFile file) async {
  final path = file.path;
  if (path.isEmpty) {
    return _uploadRawWithCap(file);
  }

  final rawLen = await File(path).length();
  if (rawLen > MediaUploadLimits.maxProfileVideoRawBytes) {
    throw MediaUploadRejectedException(
      'Video file is too large (max ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxProfileVideoRawBytes)} MB).',
    );
  }

  final sw = Stopwatch()..start();
  try {
    final meta = await VideoCompress.getMediaInfo(path);
    final durationMs = meta.duration ?? 0;
    if (durationMs > MediaUploadLimits.maxProfileVideoDurationMs) {
      final maxMin = MediaUploadLimits.maxProfileVideoDurationMs ~/ 60000;
      throw MediaUploadRejectedException(
        'Video must be at most $maxMin minutes.',
      );
    }

    final compressed = await VideoCompress.compressVideo(
      path,
      quality: VideoQuality.MediumQuality,
      deleteOrigin: false,
      includeAudio: true,
    );

    if (compressed == null ||
        compressed.path == null ||
        compressed.path!.isEmpty) {
      throw StateError('compressVideo returned no output path');
    }

    final outPath = compressed.path!;
    final bytes = await File(outPath).readAsBytes();
    sw.stop();

    appLogger.i(
      'media_prepare profile_video_compress ms=${sw.elapsedMilliseconds} '
      'bytesIn=$rawLen bytesOut=${bytes.length} durationMs=${durationMs.toStringAsFixed(0)}',
    );

    if (bytes.length > MediaUploadLimits.maxProfileVideoUploadBytes) {
      throw MediaUploadRejectedException(
        'Compressed video is still too large (max ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxProfileVideoUploadBytes)} MB). Try a shorter clip.',
      );
    }

    return Uint8List.fromList(bytes);
  } catch (e, st) {
    sw.stop();
    if (e is MediaUploadRejectedException) {
      rethrow;
    }
    appLogger.e(
      'media_prepare profile_video_compress_failed ms=${sw.elapsedMilliseconds} — falling back to raw cap',
      error: e,
      stackTrace: st,
    );
    return _uploadRawWithCap(file);
  }
}

Future<Uint8List> _uploadRawWithCap(XFile file) async {
  final bytes = await file.readAsBytes();
  if (bytes.length > MediaUploadLimits.maxProfileVideoUploadBytes) {
    throw MediaUploadRejectedException(
      'Video must be under ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxProfileVideoUploadBytes)} MB.',
    );
  }
  appLogger.w('media_prepare profile_video_raw_fallback bytes=${bytes.length}');
  return Uint8List.fromList(bytes);
}

