import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:worknow/features/auth/presentation/pages/employer_onboarding_preview_page.dart';
import 'package:worknow/features/auth/presentation/pages/role_selection_page.dart';
import 'package:worknow/features/auth/presentation/pages/worker_onboarding_preview_page.dart';

void main() {
  testWidgets('RoleSelection navigates to worker preview', (tester) async {
    final router = GoRouter(
      initialLocation: RoleSelectionPage.routePath,
      routes: [
        GoRoute(
          path: RoleSelectionPage.routePath,
          builder: (_, __) => const RoleSelectionPage(),
        ),
        GoRoute(
          path: WorkerOnboardingPreviewPage.routePath,
          builder: (_, __) => const Scaffold(body: Text('worker_preview_stub')),
        ),
        GoRoute(
          path: EmployerOnboardingPreviewPage.routePath,
          builder: (_, __) =>
              const Scaffold(body: Text('employer_preview_stub')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("I'm looking for a job"));
    await tester.pumpAndSettle();

    expect(find.text('worker_preview_stub'), findsOneWidget);
  });
}
