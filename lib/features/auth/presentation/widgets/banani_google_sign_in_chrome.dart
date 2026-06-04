import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/theme/worknow_banani_palette.dart';

/// Shared visual shell for Google sign-in (mobile tap + web GIS host).
class BananiGoogleSignInChrome extends StatelessWidget {
  const BananiGoogleSignInChrome({
    super.key,
    this.onPressed,
    this.loading = false,
    this.child,
  }) : assert(
          child != null || onPressed != null || loading,
          'Provide [child] for web GIS, or [onPressed] for a tappable button.',
        );

  static const double height = 52;

  final VoidCallback? onPressed;
  final bool loading;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(WorkNowBananiPalette.radiusMd);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: WorkNowBananiPalette.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A1D26),
            WorkNowBananiPalette.input,
          ],
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: loading
              ? _loadingContent()
              : child != null
                  ? child!
                  : _tappableContent(),
        ),
      ),
    );
  }

  /// Decorative label centered in the chrome (web GIS overlay uses this).
  static Widget centeredLabel() {
    return const Center(child: BananiGoogleSignInLabel());
  }

  Widget _loadingContent() {
    return const ColoredBox(
      color: WorkNowBananiPalette.input,
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: WorkNowBananiPalette.foreground,
          ),
        ),
      ),
    );
  }

  Widget _tappableContent() {
    return Material(
      color: WorkNowBananiPalette.input,
      child: InkWell(
        onTap: onPressed,
        child: const BananiGoogleSignInLabel(),
      ),
    );
  }
}

/// Google mark + label row (decorative or tappable).
class BananiGoogleSignInLabel extends StatelessWidget {
  const BananiGoogleSignInLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FaIcon(
          FontAwesomeIcons.google,
          size: 18,
          color: Color(0xFFEA4335),
        ),
        SizedBox(width: 12),
        Text(
          'Continue with Google',
          style: TextStyle(
            color: WorkNowBananiPalette.foreground,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}
