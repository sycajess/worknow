import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as gsi_web;

import 'banani_google_sign_in_chrome.dart';

/// Official GIS sign-in control, styled to match [BananiGoogleSignInChrome].
///
/// The visible label is our Banani row; the GIS widget is nearly transparent on
/// top so taps still go through Google's button (required for web id tokens).
Widget buildGoogleSignInRenderButton({double? minimumWidth}) {
  final width = minimumWidth == null
      ? null
      : minimumWidth.clamp(240.0, 400.0);

  return BananiGoogleSignInChrome(
    child: Stack(
      fit: StackFit.expand,
      alignment: Alignment.center,
      children: [
        BananiGoogleSignInChrome.centeredLabel(),
        Positioned.fill(
          child: Opacity(
            opacity: 0.01,
            child: Center(
              child: gsi_web.renderButton(
                configuration: gsi_web.GSIButtonConfiguration(
                  theme: gsi_web.GSIButtonTheme.filledBlack,
                  size: gsi_web.GSIButtonSize.large,
                  text: gsi_web.GSIButtonText.continueWith,
                  shape: gsi_web.GSIButtonShape.pill,
                  logoAlignment: gsi_web.GSIButtonLogoAlignment.left,
                  minimumWidth: width,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
