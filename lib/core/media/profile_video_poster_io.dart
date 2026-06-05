import 'dart:io';
import 'dart:typed_data';

import 'package:video_thumbnail/video_thumbnail.dart';

Future<Uint8List?> generateProfileVideoPoster(
  Uint8List videoBytes, {
  String fileName = 'video.mp4',
}) async {
  if (videoBytes.isEmpty) return null;

  final safeName = fileName.trim().isEmpty ? 'video.mp4' : fileName.trim();
  final tempFile = File(
    '${Directory.systemTemp.path}/poster_src_${DateTime.now().microsecondsSinceEpoch}_$safeName',
  );
  try {
    await tempFile.writeAsBytes(videoBytes, flush: true);
    return VideoThumbnail.thumbnailData(
      video: tempFile.path,
      imageFormat: ImageFormat.JPEG,
      maxWidth: 512,
      quality: 72,
      timeMs: 0,
    );
  } catch (_) {
    return null;
  } finally {
    if (await tempFile.exists()) {
      await tempFile.delete();
    }
  }
}
