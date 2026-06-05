import 'package:flutter/material.dart';

import 'showcase_video_preview_common.dart';

/// Fallback when neither web nor IO thumbnail backends are available.
class ShowcaseVideoPreview extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final poster = posterUrl?.trim() ?? '';
    if (poster.isNotEmpty) {
      return ShowcaseVideoPosterImage(
        posterUrl: poster,
        fit: fit,
        onError: () => ShowcaseVideoPreviewFallback(fit: fit),
      );
    }
    return ShowcaseVideoPreviewFallback(fit: fit);
  }
}
