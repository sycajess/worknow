import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/pages/employer_home_page.dart';
import '../../../auth/presentation/pages/worker_home_page.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../../domain/models/in_app_notification.dart';
import '../pages/notification_center_page.dart';

class NotificationDeepLinkHandler {
  const NotificationDeepLinkHandler._();

  static bool openNotification(BuildContext context, InAppNotification notification) {
    final deepLink = notification.deepLink;
    var routePath = (deepLink['routePath'] as String? ?? '').trim();
    final fallback = _resolveRoutePath(notification);

    if (!_isSupported(routePath) || routePath == NotificationCenterPage.routePath) {
      routePath = fallback;
    }

    if (_isSupported(routePath)) {
      context.go(routePath);
      return true;
    }

    final fallbackRoute =
        (deepLink['fallbackRoutePath'] as String? ?? fallback).trim();
    if (_isSupported(fallbackRoute)) {
      context.go(fallbackRoute);
      return fallbackRoute != NotificationCenterPage.routePath;
    }

    context.go(NotificationCenterPage.routePath);
    return false;
  }

  static bool openFromPayload(
    BuildContext context,
    Map<String, dynamic> deepLink,
  ) {
    final routePath = (deepLink['routePath'] as String? ?? '').trim();
    final fallback =
        (deepLink['fallbackRoutePath'] as String? ??
                NotificationCenterPage.routePath)
            .trim();
    if (_isSupported(routePath)) {
      context.go(routePath);
      return true;
    }
    if (_isSupported(fallback)) {
      context.go(fallback);
      return fallback != NotificationCenterPage.routePath;
    }
    context.go(NotificationCenterPage.routePath);
    return false;
  }

  static String _resolveRoutePath(InAppNotification notification) {
    final eventType = notification.eventType.trim().toLowerCase();
    final conversationId = _conversationId(notification);
    final deepLinkPath =
        (notification.deepLink['routePath'] as String? ?? '').trim();

    if (deepLinkPath.startsWith('/chat/') && _isSupported(deepLinkPath)) {
      return deepLinkPath;
    }

    if (conversationId.isNotEmpty &&
        (eventType.startsWith('chat_') || eventType == 'match_created')) {
      return ChatPage.routePath.replaceFirst(
        ':conversationId',
        conversationId,
      );
    }

    if (eventType == 'worker_incoming_like') {
      return WorkerHomePage.routeWithTab(WorkerHomePage.tabMatches);
    }

    if (eventType == 'shift_sent' || eventType == 'shift_completed') {
      return WorkerHomePage.routeWithTab(WorkerHomePage.tabWork);
    }

    if (eventType == 'rating_upcoming_reminder' ||
        eventType == 'rating_review_reminder') {
      if (deepLinkPath.contains('/employer/')) {
        return EmployerHomePage.routeWithTab(EmployerHomePage.tabShifts);
      }
      return WorkerHomePage.routeWithTab(WorkerHomePage.tabWork);
    }

    if (eventType.startsWith('schedule_') ||
        eventType.startsWith('video_call_')) {
      if (conversationId.isNotEmpty) {
        return ChatPage.routePath.replaceFirst(
          ':conversationId',
          conversationId,
        );
      }
      return EmployerHomePage.routeWithTab(EmployerHomePage.tabChat);
    }

    if (eventType.startsWith('contract_') ||
        eventType == 'payment_received') {
      return EmployerHomePage.routeWithTab(EmployerHomePage.tabShifts);
    }

    if (eventType.startsWith('job_') ||
        eventType == 'candidate_match_alert' ||
        eventType == 'high_demand_worker_alert') {
      return EmployerHomePage.routeWithTab(EmployerHomePage.tabJobs);
    }

    return NotificationCenterPage.routePath;
  }

  static String _conversationId(InAppNotification notification) {
    final direct = (notification.conversationId ?? '').trim();
    if (direct.isNotEmpty) return direct;
    final entity =
        (notification.entity['conversationId'] as String? ?? '').trim();
    if (entity.isNotEmpty) return entity;
    final deepLinkContext = notification.deepLink['context'];
    if (deepLinkContext is Map) {
      return (deepLinkContext['conversationId'] as String? ?? '').trim();
    }
    return '';
  }

  static bool _isSupported(String routePath) {
    if (routePath.isEmpty) return false;
    if (!routePath.startsWith('/')) return false;
    return true;
  }
}
