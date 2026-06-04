import 'package:flutter/material.dart';

import '../../../core/theme/worknow_brand_gradients.dart';

/// WorkNow brand mark with decode-size limits so the full PNG is not loaded in memory.
///
/// The source asset is 1536×1024 with letterboxing; use at least ~36 logical px wide
/// so the mark stays readable.
class WorkNowLogo extends StatelessWidget {
  const WorkNowLogo({
    super.key,
    this.width = 40,
    this.height,
    this.fit = BoxFit.contain,
    this.errorIconColor,
  });

  /// App bar / home / chat header — wide enough to read on phone screens.
  const WorkNowLogo.header({
    super.key,
    this.errorIconColor,
  })  : width = 72,
        height = 48,
        fit = BoxFit.contain;

  static const String assetPath = 'assets/images/worknow-logo.png';

  /// PNG aspect ratio (width / height).
  static const double _assetAspect = 1536 / 1024;

  final double width;
  final double? height;
  final BoxFit fit;
  final Color? errorIconColor;

  @override
  Widget build(BuildContext context) {
    final h = height ?? (width / _assetAspect);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW = (width * dpr).round().clamp(1, 1024);
    final cacheH = (h * dpr).round().clamp(1, 1024);

    return Image.asset(
      assetPath,
      width: width,
      height: h,
      fit: fit,
      cacheWidth: cacheW,
      cacheHeight: cacheH,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, _, _) => Icon(
        Icons.work_outline_rounded,
        size: (width < h ? width : h) * 0.65,
        color: errorIconColor,
      ),
    );
  }
}

/// Full-screen hero mark — same bold size on splash and landing (zooms past PNG margins).
class WorkNowLogoHeroMark extends StatelessWidget {
  const WorkNowLogoHeroMark({
    super.key,
    this.width,
    this.scale = WorkNowBrandGradients.logoHeroContentScale,
  });

  final double? width;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final w =
        width ?? WorkNowBrandGradients.heroLogoWidthForScreen(MediaQuery.sizeOf(context).width);
    final viewH = w / WorkNowBrandGradients.logoAspect;

    return ClipRect(
      child: SizedBox(
        width: w,
        height: viewH,
        child: Center(
          child: Transform.scale(
            scale: scale,
            child: WorkNowLogo(
              width: w,
              height: viewH,
            ),
          ),
        ),
      ),
    );
  }
}

/// Header logo: zooms past PNG letterboxing so the mark is readable; tight chip on light headers.
class WorkNowLogoHeaderChip extends StatelessWidget {
  const WorkNowLogoHeaderChip({
    super.key,
    this.errorIconColor,
    this.backgroundColor = Colors.white,
    this.borderRadius = 8,
    this.onDarkBackground = false,
  });

  final Color? errorIconColor;
  final Color backgroundColor;
  final double borderRadius;

  /// When true, no white chip (logo matte blends into dark headers).
  final bool onDarkBackground;

  /// Visible logo area in the app bar (after cropping empty PNG margins).
  static const double _viewWidth = 58;
  static const double _viewHeight = 38;

  /// Zoom into the asset so the W / WorkNow mark fills the view box.
  static const double _contentScale = 1.85;

  @override
  Widget build(BuildContext context) {
    final mark = ClipRect(
      child: SizedBox(
        width: _viewWidth,
        height: _viewHeight,
        child: Center(
          child: Transform.scale(
            scale: _contentScale,
            child: WorkNowLogo.header(errorIconColor: errorIconColor),
          ),
        ),
      ),
    );

    if (onDarkBackground) {
      return mark;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        child: mark,
      ),
    );
  }
}
