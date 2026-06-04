import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/auth/presentation/widgets/auth_header.dart';

void main() {
  testWidgets('AuthHeader renders onboarding title and subtitle', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AuthHeader(
            title: 'Welcome back',
            subtitle: 'Sign in to continue hiring or finding jobs.',
          ),
        ),
      ),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    expect(
      find.text('Sign in to continue hiring or finding jobs.'),
      findsOneWidget,
    );
  });
}
