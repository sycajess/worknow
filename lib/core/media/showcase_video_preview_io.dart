import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import 'showcase_video_preview_common.dart';

/// First-frame thumbnail for remote profile showcase videos (mobile/desktop).
class ShowcaseVideoPreview extends StatefulWidget {
  const ShowcaseVideoPreview({
    required this.videoUrl,
    this.posterUrl,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String videoUrl;
  final String? posterUrl;
  final BoxFit fit;

  @override
  State<ShowcaseVideoPreview> createState() => _ShowcaseVideoPreviewState();
}

class _ShowcaseVideoPreviewState extends State<ShowcaseVideoPreview> {
  static final Map<String, Uint8List> _memoryCache = {};

  late Future<Uint8List?> _thumbnailFuture;

  @override
  void initState() {
    super.initState();
    _thumbnailFuture = _loadThumbnail(widget.videoUrl);
  }

  @override
  void didUpdateWidget(covariant ShowcaseVideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl ||
        oldWidget.posterUrl != widget.posterUrl) {
      _thumbnailFuture = _loadThumbnail(widget.videoUrl);
    }
  }

  Future<Uint8List?> _loadThumbnail(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return null;

    final cached = _memoryCache[trimmed];
    if (cached != null) return cached;

    final bytes = await VideoThumbnail.thumbnailData(
      video: trimmed,
      imageFormat: ImageFormat.JPEG,
      maxWidth: 512,
      quality: 72,
      timeMs: 0,
    );
    if (bytes != null && bytes.isNotEmpty) {
      _memoryCache[trimmed] = bytes;
    }
    return bytes;
  }

  @override
  Widget build(BuildContext context) {
    final poster = widget.posterUrl?.trim() ?? '';
    if (poster.isNotEmpty) {
      return ShowcaseVideoPosterImage(
        posterUrl: poster,
        fit: widget.fit,
        onError: () => _buildGeneratedThumbnail(),
      );
    }
    return _buildGeneratedThumbnail();
  }

  Widget _buildGeneratedThumbnail() {
    return FutureBuilder<Uint8List?>(
      future: _thumbnailFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const ShowcaseVideoPreviewLoading();
        }

        final bytes = snapshot.data;
        if (bytes == null || bytes.isEmpty) {
          return ShowcaseVideoPreviewFallback(fit: widget.fit);
        }

        return Image.memory(
          bytes,
          fit: widget.fit,
          width: double.infinity,
          height: double.infinity,
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) =>
              ShowcaseVideoPreviewFallback(fit: widget.fit),
        );
      },
    );
  }
}
