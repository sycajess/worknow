import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/auth/presentation/widgets/swipe_to_start_control.dart';

void main() {
  testWidgets('completeSwipeForTest invokes onComplete', (tester) async {
    var completed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: SwipeToStartControl(
                onComplete: () => completed = true,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    final state = tester.state<SwipeToStartControlState>(
      find.byType(SwipeToStartControl),
    );
    state.completeSwipeForTest();

    expect(completed, isTrue);
  });
}
