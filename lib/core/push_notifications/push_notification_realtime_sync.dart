import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/employer_nav_badge_providers.dart';
import '../../features/auth/presentation/providers/worker_nav_badge_providers.dart';
import '../../features/contracts_payroll/presentation/providers/contracts_payroll_providers.dart';
import '../../features/job_posting/presentation/providers/job_posting_providers.dart';
import '../../features/notifications/presentation/providers/notification_providers.dart';
import '../../features/swipe/presentation/providers/employer_likes_providers.dart';
import '../../features/swipe/presentation/providers/worker_likes_providers.dart';
import '../push_notifications/push_notification_service.dart';

/// Keeps foreground FCM delivery in sync with live Riverpod streams.
final pushNotificationRealtimeSyncProvider = Provider<void>((ref) {
  final subscription = PushNotificationService.instance.foregroundMessages.listen(
    (message) {
      final eventType = (message.data['eventType'] as String? ?? '')
          .trim()
          .toLowerCase();

      ref.invalidate(unreadInAppNotificationCountProvider);
      ref.invalidate(userInAppNotificationsProvider);

      if (eventType.contains('chat') ||
          eventType.contains('message') ||
          message.data['conversationId'] != null) {
        ref.invalidate(workerChatConversationsProvider);
        ref.invalidate(employerChatConversationsProvider);
        ref.read(workerNavSeenRevisionProvider.notifier).state++;
        ref.read(employerNavSeenRevisionProvider.notifier).state++;
      }

      if (eventType.contains('match') ||
          eventType.contains('like') ||
          message.data['matchId'] != null) {
        ref.invalidate(workerIncomingLikesProvider);
        ref.invalidate(employerIncomingWorkerLikesProvider);
        ref.invalidate(workerChatConversationsProvider);
        ref.invalidate(employerChatConversationsProvider);
        ref.invalidate(unreadInAppNotificationCountProvider);
        ref.invalidate(userInAppNotificationsProvider);
        ref.read(workerNavSeenRevisionProvider.notifier).state++;
        ref.read(employerNavSeenRevisionProvider.notifier).state++;
      }

      if (eventType.contains('shift') ||
          eventType.contains('contract') ||
          eventType.contains('payroll')) {
        ref.invalidate(workerShiftLogsProvider);
        ref.invalidate(employerShiftLogsProvider);
        ref.invalidate(workerContractsProvider);
        ref.invalidate(employerContractsProvider);
        ref.invalidate(employerJobPostingsProvider);
        ref.read(workerNavSeenRevisionProvider.notifier).state++;
        ref.read(employerNavSeenRevisionProvider.notifier).state++;
      }
    },
  );

  ref.onDispose(subscription.cancel);
});
