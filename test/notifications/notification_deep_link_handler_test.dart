import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:worknow/features/auth/presentation/pages/worker_home_page.dart';
import 'package:worknow/features/notifications/domain/models/in_app_notification.dart';
import 'package:worknow/features/notifications/presentation/pages/notification_center_page.dart';
import 'package:worknow/features/notifications/presentation/utils/notification_deep_link_handler.dart';

void main() {
  group('NotificationDeepLinkHandler', () {
    testWidgets('navigates to /chat/:id when routePath supported', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: NotificationCenterPage.routePath,
        routes: [
          GoRoute(
            path: NotificationCenterPage.routePath,
            builder: (_, __) =>
                const Scaffold(body: Text('notifications_home')),
          ),
          GoRoute(
            path: '/chat/:conversationId',
            builder: (_, state) => Scaffold(
              body: Text('chat_${state.pathParameters['conversationId']}'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      final ctx = tester.element(find.byType(Scaffold));
      final opened =
          NotificationDeepLinkHandler.openFromPayload(ctx, <String, dynamic>{
            'routePath': '/chat/conv_123',
            'fallbackRoutePath': NotificationCenterPage.routePath,
          });

      expect(opened, isTrue);
      await tester.pumpAndSettle();
      expect(find.text('chat_conv_123'), findsOneWidget);
    });

    testWidgets('falls back when routePath format is unsupported', (tester) async {
      final router = GoRouter(
        initialLocation: '/notifications',
        routes: [
          GoRoute(
            path: '/notifications',
            builder: (_, __) =>
                const Scaffold(body: Text('notifications_home')),
          ),
          GoRoute(
            path: '/chat/:conversationId',
            builder: (_, state) => Scaffold(
              body: Text('chat_${state.pathParameters['conversationId']}'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      final ctx = tester.element(find.byType(Scaffold));
      final opened = NotificationDeepLinkHandler.openFromPayload(
        ctx,
        <String, dynamic>{
          'routePath': 'unknown/route',
          'fallbackRoutePath': '/notifications',
        },
      );

      expect(opened, isFalse);
      await tester.pumpAndSettle();
      expect(find.text('notifications_home'), findsOneWidget);
    });

    testWidgets('openNotification routes match to chat from conversationId', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: NotificationCenterPage.routePath,
        routes: [
          GoRoute(
            path: NotificationCenterPage.routePath,
            builder: (_, __) =>
                const Scaffold(body: Text('notifications_home')),
          ),
          GoRoute(
            path: '/chat/:conversationId',
            builder: (_, state) => Scaffold(
              body: Text('chat_${state.pathParameters['conversationId']}'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      final ctx = tester.element(find.byType(Scaffold));
      final notification = InAppNotification(
        id: 'n1',
        notificationEventId: 'e1',
        eventType: 'match_created',
        title: 'New match',
        body: 'generic',
        read: false,
        actorUid: 'employer_1',
        entity: const {},
        payload: const {},
        deepLink: const {},
        matchId: 'match_1',
        conversationId: 'conv_abc',
        createdAt: null,
      );

      final opened = NotificationDeepLinkHandler.openNotification(
        ctx,
        notification,
      );

      expect(opened, isTrue);
      await tester.pumpAndSettle();
      expect(find.text('chat_conv_abc'), findsOneWidget);
    });

    testWidgets('openNotification routes worker like to matches tab', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: NotificationCenterPage.routePath,
        routes: [
          GoRoute(
            path: NotificationCenterPage.routePath,
            builder: (_, __) =>
                const Scaffold(body: Text('notifications_home')),
          ),
          GoRoute(
            path: WorkerHomePage.routePath,
            builder: (_, state) => Scaffold(
              body: Text('worker_tab_${state.uri.queryParameters['tab']}'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      final ctx = tester.element(find.byType(Scaffold));
      final notification = InAppNotification(
        id: 'n2',
        notificationEventId: 'e2',
        eventType: 'worker_incoming_like',
        title: 'New like',
        body: 'generic',
        read: false,
        actorUid: 'employer_1',
        entity: const {},
        payload: const {},
        deepLink: const {},
        matchId: null,
        conversationId: null,
        createdAt: null,
      );

      final opened = NotificationDeepLinkHandler.openNotification(
        ctx,
        notification,
      );

      expect(opened, isTrue);
      await tester.pumpAndSettle();
      expect(find.text('worker_tab_matches'), findsOneWidget);
    });
  });
}
