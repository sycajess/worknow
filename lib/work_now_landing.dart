import 'package:flutter/material.dart';

import 'features/auth/presentation/pages/work_now_marketing_landing_page.dart';

/// Passed via GoRouter [extra] when navigating from [SplashPage].
class WorkNowLandingLaunchExtra {
  const WorkNowLandingLaunchExtra({this.fromSplash = false});

  final bool fromSplash;
}

class WorkNowLandingPage extends StatelessWidget {
  const WorkNowLandingPage({super.key, this.launchExtra});

  final WorkNowLandingLaunchExtra? launchExtra;

  static const String routeName = 'work-now-landing';
  static const String routePath = '/landing';

  @override
  Widget build(BuildContext context) {
    return WorkNowMarketingLandingPage(
      fromSplash: launchExtra?.fromSplash ?? false,
    );
  }
}
