import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';

Future<Uint8List?> generateProfileVideoPoster(
  Uint8List videoBytes, {
  String fileName = 'video.mp4',
}) {
  final ext = fileName.contains('.')
      ? fileName.split('.').last.toLowerCase()
      : 'mp4';
  final mimeType = ext == 'mov' ? 'video/quicktime' : 'video/mp4';
  return captureProfileVideoPosterFromBytes(videoBytes, mimeType: mimeType);
}

Future<Uint8List?> captureProfileVideoPosterFromBytes(
  Uint8List videoBytes, {
  String mimeType = 'video/mp4',
}) async {
  if (videoBytes.isEmpty) return null;

  final blob = html.Blob([videoBytes], mimeType);
  final objectUrl = html.Url.createObjectUrlFromBlob(blob);
  try {
    final video = html.VideoElement()
      ..src = objectUrl
      ..muted = true
      ..defaultMuted = true
      ..preload = 'auto'
      ..setAttribute('playsinline', 'true');

    await video.onLoadedData.first;
    if (video.videoWidth <= 0 || video.videoHeight <= 0) {
      return null;
    }

    video.currentTime = 0.05;
    await video.onSeeked.first;

    final canvas = html.CanvasElement(
      width: video.videoWidth,
      height: video.videoHeight,
    );
    canvas.context2D.drawImage(video, 0, 0);

    final dataUrl = canvas.toDataUrl('image/jpeg', 0.82);
    final comma = dataUrl.indexOf(',');
    if (comma == -1) return null;
    return base64Decode(dataUrl.substring(comma + 1));
  } catch (_) {
    return null;
  } finally {
    html.Url.revokeObjectUrl(objectUrl);
  }
}
