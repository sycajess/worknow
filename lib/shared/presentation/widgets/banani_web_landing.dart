import 'package:flutter/material.dart';

import '../../../core/theme/worknow_banani_palette.dart';
import 'banani_landing_swipe_card.dart';
import 'banani_onboarding_widgets.dart';

/// Banani [Mobile Landing (Unfolded)] adapted for desktop/web viewports.
class BananiWebLanding extends StatelessWidget {
  const BananiWebLanding({
    super.key,
    required this.onSignUp,
    required this.onLogin,
  });

  final VoidCallback onSignUp;
  final VoidCallback onLogin;

  static const double _wideBreakpoint = 720;

  static bool shouldUse(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= _wideBreakpoint;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompactWide = size.width < 960;

    return Scaffold(
      backgroundColor: WorkNowBananiPalette.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const BananiScreenBackground(child: SizedBox.expand()),
          const Align(
            alignment: Alignment.topCenter,
            child: FractionallySizedBox(
              heightFactor: 0.52,
              widthFactor: 1,
              child: _WebWaveHeader(),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, viewport) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: viewport.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 24,
                            ),
                            child: isCompactWide
                                ? _CompactWideLayout(
                                    onSignUp: onSignUp,
                                    onLogin: onLogin,
                                  )
                                : _SplitLayout(
                                    onSignUp: onSignUp,
                                    onLogin: onLogin,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SplitLayout extends StatelessWidget {
  const _SplitLayout({
    required this.onSignUp,
    required this.onLogin,
  });

  final VoidCallback onSignUp;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: _HeroColumn(compact: false),
        ),
        const SizedBox(width: 48),
        Expanded(
          child: _AuthColumn(
            onSignUp: onSignUp,
            onLogin: onLogin,
            maxButtonWidth: 360,
          ),
        ),
      ],
    );
  }
}

class _CompactWideLayout extends StatelessWidget {
  const _CompactWideLayout({
    required this.onSignUp,
    required this.onLogin,
  });

  final VoidCallback onSignUp;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _HeroColumn(compact: true),
        const SizedBox(height: 32),
        _AuthColumn(
          onSignUp: onSignUp,
          onLogin: onLogin,
          maxButtonWidth: 400,
        ),
      ],
    );
  }
}

class _HeroColumn extends StatelessWidget {
  const _HeroColumn({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cardWidth = compact ? 280.0 : 320.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BananiBrandMark(
          size: compact ? 44 : 52,
          iconSize: compact ? 22 : 26,
          showGlow: false,
        ),
        const SizedBox(height: 12),
        const Text(
          'WorkNow',
          style: TextStyle(
            color: WorkNowBananiPalette.foreground,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'SWIPE • MATCH • WORK',
          style: TextStyle(
            color: WorkNowBananiPalette.primary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
        SizedBox(height: compact ? 20 : 28),
        SizedBox(
          width: cardWidth,
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: WorkNowBananiPalette.primary.withValues(alpha: 0.22),
                          blurRadius: 40,
                          spreadRadius: 4,
                        ),
                        BoxShadow(
                          color: WorkNowBananiPalette.primary.withValues(alpha: 0.12),
                          blurRadius: 32,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: const BananiLandingSwipeCard(),
                    ),
                  ),
                ),
                const Positioned(
                  bottom: -20,
                  child: BananiLandingActionButtons(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 36),
      ],
    );
  }
}

class _AuthColumn extends StatelessWidget {
  const _AuthColumn({
    required this.onSignUp,
    required this.onLogin,
    required this.maxButtonWidth,
  });

  final VoidCallback onSignUp;
  final VoidCallback onLogin;
  final double maxButtonWidth;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Welcome!',
          style: TextStyle(
            color: WorkNowBananiPalette.foreground,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Connecting hospitality talent with opportunity.',
          style: TextStyle(
            color: WorkNowBananiPalette.mutedForeground,
            fontSize: 15,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 32),
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxButtonWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BananiFilledPillButton(
                  label: 'Create Account',
                  onPressed: onSignUp,
                ),
                const SizedBox(height: 12),
                BananiOutlinePillButton(
                  label: 'Login',
                  onPressed: onLogin,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'By signing in you agree with our Terms of Service',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: WorkNowBananiPalette.mutedForeground,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _WebWaveHeader extends StatelessWidget {
  const _WebWaveHeader();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                WorkNowBananiPalette.primary.withValues(alpha: 0.15),
                WorkNowBananiPalette.primary.withValues(alpha: 0.1),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth.isFinite && constraints.maxWidth > 0
                  ? constraints.maxWidth
                  : MediaQuery.sizeOf(context).width;
              return SizedBox(
                width: width,
                height: 56,
                child: CustomPaint(
                  size: Size(width, 56),
                  painter: _WebWavePainter(color: WorkNowBananiPalette.background),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WebWavePainter extends CustomPainter {
  _WebWavePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 ||
        size.height <= 0 ||
        !size.width.isFinite ||
        !size.height.isFinite) {
      return;
    }
    final path = Path()
      ..moveTo(0, size.height * 0.55)
      ..cubicTo(
        size.width * 0.3,
        size.height * 1.2,
        size.width * 0.7,
        size.height * 0.1,
        size.width,
        size.height * 0.65,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
