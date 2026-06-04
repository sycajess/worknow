import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Breakpoints for Banani layouts (mobile-first, enhanced on web/desktop).
abstract final class BananiBreakpoints {
  static const double compact = 600;
  static const double tablet = 900;
  static const double desktop = 1200;

  static bool isWebWide(BuildContext context) =>
      kIsWeb && MediaQuery.sizeOf(context).width >= tablet;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktop;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compact;

  /// Max width for phone-first app panels (auth, onboarding, tab content).
  static double appPanelMaxWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (!kIsWeb) return double.infinity;
    if (width >= desktop) return 560;
    if (width >= tablet) return 520;
    if (width >= compact) return 480;
    return double.infinity;
  }

  /// Max width for marketing-adjacent flows (role pick, setup).
  static double flowMaxWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (!kIsWeb) return double.infinity;
    if (width >= desktop) return 720;
    if (width >= tablet) return 640;
    return double.infinity;
  }

  static EdgeInsets pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= desktop) {
      return const EdgeInsets.symmetric(horizontal: 40, vertical: 24);
    }
    if (width >= compact) {
      return const EdgeInsets.symmetric(horizontal: 28, vertical: 20);
    }
    return const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
  }

  /// Phone-width viewport in a mobile browser (e.g. iPhone 14 Pro Max @ 430px).
  static bool isMobileWebPhone(MediaQueryData media) =>
      kIsWeb && media.size.width < compact;

  static bool isMobileWebPhoneContext(BuildContext context) =>
      isMobileWebPhone(MediaQuery.of(context));

  /// Bottom-nav and tab labels — boost on phone-width viewports.
  static double navLabelFontSize(BuildContext context) =>
      isCompact(context) ? 13 : 10;

  /// Secondary lines under page titles and section headers.
  static double captionFontSize(BuildContext context) =>
      isCompact(context) ? 14 : 12;

  /// Uppercase kickers (Discover, step labels, etc.).
  static double kickerFontSize(BuildContext context) =>
      isCompact(context) ? 12 : 10;

  /// Tab / page titles on compact phones.
  static double tabTitleFontSize(BuildContext context, {double base = 24}) =>
      isCompact(context) ? base + 2 : base;

  /// Bumps hardcoded label sizes on compact layouts (before text scaler).
  static double compactFontSize(BuildContext context, double size) {
    if (!isCompact(context)) return size;
    if (size <= 11) return size + 2;
    if (size <= 14) return size + 1;
    if (size <= 20) return size + 2;
    return size + 1;
  }

  /// Normalizes text scaling: boosts legibility on phone-width web, caps extremes.
  static MediaQueryData normalizeTextScale(
    MediaQueryData media, {
    double maxDesktop = 1.2,
    double maxPhone = 1.5,
  }) {
    var scale = media.textScaler.scale(1);
    final phone = media.size.width < compact;

    if (phone) {
      final floor = isMobileWebPhone(media) ? 1.36 : 1.14;
      if (scale < floor) scale = floor;
      if (scale > maxPhone) scale = maxPhone;
    } else if (scale > maxDesktop) {
      scale = maxDesktop;
    }

    if ((scale - media.textScaler.scale(1)).abs() < 0.001) return media;
    return media.copyWith(textScaler: TextScaler.linear(scale));
  }

  /// Prevents accessibility text scaling from blowing up fixed-height UI.
  static MediaQueryData clampTextScale(MediaQueryData media, {double max = 1.2}) =>
      normalizeTextScale(media, maxDesktop: max);

  /// Horizontal inset for full-bleed cards on very narrow phones.
  static double cardHorizontalInset(BuildContext context) {
    return isCompact(context) ? 12 : 16;
  }
}

/// Sizes for the five-icon swipe dock (replay / pass / bolt / like / star).
class BananiSwipeActionMetrics {
  const BananiSwipeActionMetrics({
    required this.gap,
    required this.smallChipSize,
    required this.largeChipSize,
    required this.scaleToFit,
  });

  final double gap;
  final double smallChipSize;
  final double largeChipSize;
  final bool scaleToFit;

  static const double _naturalWidth = 244;

  static BananiSwipeActionMetrics forMaxWidth(double maxWidth) {
    if (!maxWidth.isFinite || maxWidth <= 0) {
      return const BananiSwipeActionMetrics(
        gap: 10,
        smallChipSize: 36,
        largeChipSize: 48,
        scaleToFit: true,
      );
    }
    if (maxWidth < _naturalWidth - 48) {
      return const BananiSwipeActionMetrics(
        gap: 6,
        smallChipSize: 30,
        largeChipSize: 40,
        scaleToFit: true,
      );
    }
    if (maxWidth < _naturalWidth) {
      return const BananiSwipeActionMetrics(
        gap: 8,
        smallChipSize: 32,
        largeChipSize: 44,
        scaleToFit: true,
      );
    }
    return const BananiSwipeActionMetrics(
      gap: 10,
      smallChipSize: 36,
      largeChipSize: 48,
      scaleToFit: true,
    );
  }
}
