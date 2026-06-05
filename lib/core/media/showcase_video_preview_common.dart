import 'package:flutter/material.dart';

class ShowcaseVideoPreviewFallback extends StatelessWidget {
  const ShowcaseVideoPreviewFallback({this.fit = BoxFit.cover, super.key});

  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0F172A),
      alignment: Alignment.center,
      child: Icon(
        Icons.videocam_outlined,
        size: 32,
        color: Colors.white.withValues(alpha: 0.55),
      ),
    );
  }
}

class ShowcaseVideoPreviewLoading extends StatelessWidget {
  const ShowcaseVideoPreviewLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0F172A),
      alignment: Alignment.center,
      child: const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Color(0xFFF5C542),
        ),
      ),
    );
  }
}

/// Network poster image used when a stored thumbnail URL exists.
class ShowcaseVideoPosterImage extends StatelessWidget {
  const ShowcaseVideoPosterImage({
    required this.posterUrl,
    required this.fit,
    required this.onError,
    super.key,
  });

  final String posterUrl;
  final BoxFit fit;
  final Widget Function() onError;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      posterUrl,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => onError(),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const ShowcaseVideoPreviewLoading();
      },
    );
  }
}
