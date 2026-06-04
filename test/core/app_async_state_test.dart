import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/core/ui/app_async_state.dart';

void main() {
  group('App async UI states', () {
    testWidgets('AppLoadingState shows progress indicator', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AppLoadingState(message: 'Loading…')),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading…'), findsOneWidget);
    });

    testWidgets('AppErrorState shows retry when onRetry set', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppErrorState(
              message: 'Failed.',
              onRetry: () {
                tapped = true;
              },
            ),
          ),
        ),
      );
      expect(find.text('Failed.'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(tapped, isTrue);
    });

    testWidgets('AppEmptyState shows retry TextButton when onRetry set', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppEmptyState(
              message: 'Nothing here.',
              onRetry: () {
                tapped = true;
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Retry'));
      expect(tapped, isTrue);
    });
  });
}
