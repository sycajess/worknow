import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/auth/presentation/providers/auth_providers.dart';
import 'package:worknow/features/swipe/presentation/pages/swipe_demo_page.dart';

import '../support/widget_test_doubles.dart';

void main() {
  testWidgets('SwipeDemoPage reaches Discover title after feed loads', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: const MaterialApp(home: SwipeDemoPage()),
      ),
    );

    expect(find.text('Discover'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Discover'), findsOneWidget);
  });
}
