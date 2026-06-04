import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/routing/app_route_guard.dart';
import '../../auth/presentation/pages/work_now_marketing_landing_page.dart';
import '../../../work_now_landing.dart';

/// App entry: Banani swipe landing. Signed-in users are routed away once auth is ready.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  static const String routeName = 'splash';
  static const String routePath = '/';

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _navigatingAway = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
    unawaited(_runLaunchSequence());
  }

  Future<void> _runLaunchSequence() async {
    await _waitForAuthReady();
    if (!mounted) {
      return;
    }

    final destination = await AppRouteGuard.resolvePostSplashDestination();
    if (!mounted) {
      return;
    }

    if (destination != WorkNowLandingPage.routePath) {
      setState(() => _navigatingAway = true);
      context.go(destination);
    }
  }

  Future<void> _waitForAuthReady() async {
    const poll = Duration(milliseconds: 16);
    final deadline = DateTime.now().add(const Duration(seconds: 4));
    while (!AuthSession.isInitialized) {
      if (!mounted || DateTime.now().isAfter(deadline)) {
        return;
      }
      await Future<void>.delayed(poll);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_navigatingAway) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0E12),
        body: SizedBox.expand(),
      );
    }

    return const WorkNowMarketingLandingPage(
      fromSplash: true,
      launchReady: true,
    );
  }
}
