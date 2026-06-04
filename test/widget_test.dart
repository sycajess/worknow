import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/auth/data/app_launch_store.dart';
import 'package:worknow/features/auth/presentation/pages/work_now_marketing_landing_page.dart';
import 'package:worknow/features/auth/presentation/providers/app_launch_provider.dart';
import 'package:worknow/features/auth/presentation/widgets/swipe_to_start_control.dart';

import 'support/widget_test_doubles.dart';

void main() {
  testWidgets('landing shows Get Started swipe CTA', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appLaunchStoreProvider.overrideWithValue(
            AppLaunchStore(storage: MemorySecureStorage()),
          ),
        ],
        child: const MaterialApp(
          home: WorkNowMarketingLandingPage(fromSplash: false),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Get Started'), findsOneWidget);
    expect(find.byKey(SwipeToStartControl.trackKey), findsOneWidget);
  });

  testWidgets('landing shows auth pills after swipe completes', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appLaunchStoreProvider.overrideWithValue(
            AppLaunchStore(storage: MemorySecureStorage()),
          ),
        ],
        child: const MaterialApp(
          home: WorkNowMarketingLandingPage(fromSplash: false),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final swipeState = tester.state<SwipeToStartControlState>(
      find.byType(SwipeToStartControl),
    );
    swipeState.completeSwipeForTest();

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
