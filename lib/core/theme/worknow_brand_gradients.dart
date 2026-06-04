import 'package:flutter/material.dart';

/// WorkNow midnight brand gradient (#0B1220 → #111C33).
abstract final class WorkNowBrandGradients {
  static const Color midnightTop = Color(0xFF0B1220);
  static const Color midnightBottom = Color(0xFF111C33);

  /// PNG aspect ratio (width / height).
  static const double logoAspect = 1536 / 1024;

  /// Zoom past PNG letterboxing so the mark matches splash visual weight.
  static const double logoHeroContentScale = 1.85;

  /// Splash: large centered mark.
  static const double logoWidthScreenFraction = 0.92;
  static const double logoWidthHeroMax = 420;
  static const double logoWidthHeroMin = 300;

  /// Landing: smaller so it stays on screen (swipe CTA + safe areas).
  static const double logoLandingScreenFraction = 0.76;
  static const double logoLandingWidthMax = 280;
  static const double logoLandingWidthMin = 220;
  static const double logoLandingContentScale = 1.5;

  static double heroLogoWidthForScreen(double screenWidth) {
    return (screenWidth * logoWidthScreenFraction)
        .clamp(logoWidthHeroMin, logoWidthHeroMax);
  }

  static double landingLogoWidthForScreen(double screenWidth) {
    return (screenWidth * logoLandingScreenFraction)
        .clamp(logoLandingWidthMin, logoLandingWidthMax);
  }

  static const LinearGradient midnight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [midnightTop, midnightBottom],
  );

  /// Slightly lifted gradient for splash → landing transition brighten.
  static const LinearGradient midnightBright = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF101A2E),
      Color(0xFF162040),
    ],
  );

  static double logoHeightForWidth(double width) => width / logoAspect;

  static Widget background({Widget? child}) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: midnight),
      child: child,
    );
  }
}
