import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

import 'showcase_video_preview_common.dart';

/// Web: paused HTML video element shows the first frame without native plugins.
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
  String? _viewType;
  bool _videoFailed = false;

  @override
  void initState() {
    super.initState();
    _registerVideoView();
  }

  @override
  void didUpdateWidget(covariant ShowcaseVideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _videoFailed = false;
      _registerVideoView(force: true);
    }
  }

  void _registerVideoView({bool force = false}) {
    final url = widget.videoUrl.trim();
    if (url.isEmpty) {
      setState(() => _videoFailed = true);
      return;
    }

    final nextViewType =
        'showcase-video-${url.hashCode}-${DateTime.now().microsecondsSinceEpoch}';
    if (!force && _viewType == nextViewType) return;

    ui_web.platformViewRegistry.registerViewFactory(nextViewType, (int _) {
      final video = html.VideoElement()
        ..src = url
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = _objectFitCss(widget.fit)
        ..muted = true
        ..defaultMuted = true
        ..controls = false
        ..loop = false
        ..preload = 'auto'
        ..setAttribute('playsinline', 'true');

      final poster = widget.posterUrl?.trim() ?? '';
      if (poster.isNotEmpty) {
        video.poster = poster;
      }

      video.onError.listen((_) {
        if (mounted) {
          setState(() => _videoFailed = true);
        }
      });

      video.onLoadedData.listen((_) async {
        try {
          if (video.currentTime <= 0) {
            video.currentTime = 0.05;
          }
          video.pause();
        } catch (_) {}
      });

      return video;
    });

    setState(() => _viewType = nextViewType);
  }

  @override
  Widget build(BuildContext context) {
    final poster = widget.posterUrl?.trim() ?? '';
    if (poster.isNotEmpty) {
      return ShowcaseVideoPosterImage(
        posterUrl: poster,
        fit: widget.fit,
        onError: () {
          if (!_videoFailed && _viewType != null) {
            return HtmlElementView(viewType: _viewType!);
          }
          return ShowcaseVideoPreviewFallback(fit: widget.fit);
        },
      );
    }

    if (_videoFailed || _viewType == null) {
      return ShowcaseVideoPreviewFallback(fit: widget.fit);
    }

    return HtmlElementView(viewType: _viewType!);
  }

  String _objectFitCss(BoxFit fit) {
    return switch (fit) {
      BoxFit.contain => 'contain',
      BoxFit.fill => 'fill',
      BoxFit.fitWidth => 'scale-down',
      BoxFit.fitHeight => 'scale-down',
      BoxFit.none => 'none',
      BoxFit.cover => 'cover',
      BoxFit.scaleDown => 'scale-down',
    };
  }
}
