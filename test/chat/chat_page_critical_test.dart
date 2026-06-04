import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/auth/presentation/providers/auth_providers.dart';
import 'package:worknow/features/chat/presentation/pages/chat_page.dart';

import '../support/widget_test_doubles.dart';

void main() {
  testWidgets('ChatPage prompts sign-in when user is not authenticated', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository(user: null)),
        ],
        child: const MaterialApp(home: ChatPage(conversationId: 'c1')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Sign in to access chat.'), findsOneWidget);
  });
}
