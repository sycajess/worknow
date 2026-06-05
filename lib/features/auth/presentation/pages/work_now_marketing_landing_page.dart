import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../shared/presentation/widgets/banani_landing_swipe_card.dart';
import '../../../../shared/presentation/widgets/banani_mobile_landing_swipe_brand.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../../../../shared/presentation/widgets/banani_web_landing.dart';
import '../widgets/swipe_to_start_control.dart';
import 'sign_in_page.dart';
import 'terms_and_conditions_page.dart';

/// Banani landing: swipe intro → unfolded preview with auth pills.
class WorkNowMarketingLandingPage extends ConsumerStatefulWidget {
  const WorkNowMarketingLandingPage({
    super.key,
    this.fromSplash = false,
    this.launchReady = true,
  });

  final bool fromSplash;

  /// When false (app splash still loading), swipe CTA stays hidden.
  final bool launchReady;

  @override
  ConsumerState<WorkNowMarketingLandingPage> createState() =>
      _WorkNowMarketingLandingPageState();
}

enum _LandingPhase { swipe, unfolding }

class _WorkNowMarketingLandingPageState
    extends ConsumerState<WorkNowMarketingLandingPage>
    with TickerProviderStateMixin {
  _LandingPhase _phase = _LandingPhase.swipe;

  late final AnimationController _entranceController;
  late final AnimationController _unfoldController;
  late final Animation<double> _swipeEntranceOpacity;
  late final Animation<Offset> _swipeEntranceSlide;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _swipeEntranceOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.35, 1, curve: Curves.easeOutCubic),
    );
    _swipeEntranceSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.35, 1, curve: Curves.easeOutCubic),
      ),
    );

    _unfoldController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    if (widget.fromSplash) {
      _entranceController.value = 1;
    } else {
      unawaited(_entranceController.forward());
    }
  }

  void _onSwipeComplete() {
    if (_phase != _LandingPhase.swipe) {
      return;
    }
    setState(() => _phase = _LandingPhase.unfolding);
    unawaited(_unfoldController.forward(from: 0));
  }

  void _goAuth({required int tab}) {
    if (!mounted) {
      return;
    }
    final path = tab == 1
        ? TermsAndConditionsPage.routePath
        : SignInPage.routePath;
    context.go(path);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _unfoldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb && BananiWebLanding.shouldUse(context)) {
      return BananiWebLanding(
        onSignUp: () => _goAuth(tab: 1),
        onLogin: () => _goAuth(tab: 0),
      );
    }

    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final topPad = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: WorkNowBananiPalette.background,
      body: AnimatedBuilder(
        animation: Listenable.merge([_entranceController, _unfoldController]),
        builder: (context, _) {
          final unfold = _phase == _LandingPhase.unfolding
              ? Curves.easeInOutCubic.transform(_unfoldController.value)
              : 0.0;
          final swipeFade = (1 - (unfold * 2.2).clamp(0.0, 1.0)) *
              _swipeEntranceOpacity.value;

          double unfoldInterval(double start, double end) {
            if (end <= start) return unfold.clamp(0.0, 1.0);
            return ((unfold - start) / (end - start)).clamp(0.0, 1.0);
          }

          final compactHeaderT =
              Curves.easeOutCubic.transform(unfoldInterval(0.32, 0.58));
          final imageT =
              Curves.easeOutCubic.transform(unfoldInterval(0.12, 0.72));
          final footerT = Curves.easeOutCubic.transform(
            unfoldInterval(0.35, 1.0),
          );
          final showUnfoldFooter = _phase == _LandingPhase.unfolding;

          return Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(
                color: WorkNowBananiPalette.background,
                child: SizedBox.expand(),
              ),
              SafeArea(
                child: Column(
                  children: [
                    if (unfold > 0.32)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          topPad > 0 ? 8 : 12,
                          20,
                          0,
                        ),
                        child: Opacity(
                          opacity: compactHeaderT,
                          child: Transform.translate(
                            offset: Offset(0, (1 - compactHeaderT) * -20),
                            child: Transform.scale(
                              scale: 0.92 + compactHeaderT * 0.08,
                              child: const BananiMobileLandingSwipeBrand(
                                compact: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: ClipRect(
                        child: Stack(
                          clipBehavior: Clip.hardEdge,
                          alignment: Alignment.center,
                          children: [
                            if (unfold <= 0.35)
                              Opacity(
                                opacity: ((1 - unfold / 0.35).clamp(0.0, 1.0)) *
                                    swipeFade,
                                child: const BananiMobileLandingSwipeBrand(),
                              ),
                            if (unfold > 0.12)
                              Positioned.fill(
                                child: Opacity(
                                  opacity: imageT,
                                  child: Transform.scale(
                                    scale: 0.76 + imageT * 0.24,
                                    child: const BananiLandingSwipeCard(),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (showUnfoldFooter)
                      Padding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, bottomPad),
                        child: _UnfoldFooter(
                          progress: footerT,
                          onSignUp: () => _goAuth(tab: 1),
                          onLogin: () => _goAuth(tab: 0),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                        child: IgnorePointer(
                          ignoring: !widget.launchReady,
                          child: AnimatedOpacity(
                            opacity: widget.launchReady ? swipeFade : 0,
                            duration: const Duration(milliseconds: 360),
                            curve: Curves.easeOut,
                            child: Transform.translate(
                              offset: Offset(0, unfold * 48),
                              child: SlideTransition(
                                position: _swipeEntranceSlide,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: bottomPad),
                                  child: SwipeToStartControl(
                                    enabled: widget.launchReady &&
                                        _phase == _LandingPhase.swipe,
                                    onComplete: _onSwipeComplete,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _UnfoldFooter extends StatelessWidget {
  const _UnfoldFooter({
    required this.progress,
    required this.onSignUp,
    required this.onLogin,
  });

  final double progress;
  final VoidCallback onSignUp;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final t = progress.clamp(0.0, 1.0);

    return Transform.translate(
      offset: Offset(0, (1 - t) * 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BananiFilledPillButton(
            label: 'Create Account',
            onPressed: onSignUp,
          ),
          const SizedBox(height: 12),
          BananiOutlinePillButton(
            label: 'Login',
            onPressed: onLogin,
            foregroundColor: WorkNowBananiPalette.foreground,
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'By signing in you agree with our Terms of Service',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: WorkNowBananiPalette.mutedForeground.withValues(
                  alpha: t.clamp(0.35, 1.0),
                ),
                fontSize: 13,
                height: 1.45,
                letterSpacing: 0.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
