import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/providers/employer_nav_badge_providers.dart';
import '../../../auth/presentation/providers/worker_nav_badge_providers.dart';
import '../../../chat/data/chat_conversations_list_cache.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';

/// Bumped when a mutual match unlocks chat so [ChatListPage] rebinds its stream.
final chatConversationsRefreshSignalProvider = StateProvider<int>((ref) => 0);

/// Forces chat list streams to reload after a mutual match unlocks chat.
void refreshChatListsAfterMatch(WidgetRef ref, {required bool isWorker}) {
  final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid.trim();
  if (uid == null || uid.isEmpty) return;

  ChatConversationsListCache.instance.clearForUser(uid);
  ref.read(chatConversationsRefreshSignalProvider.notifier).state++;
  if (isWorker) {
    ref.invalidate(workerChatConversationsProvider);
  } else {
    ref.invalidate(employerChatConversationsProvider);
  }
}

/// Chat list + notification bell after match/conversation realtime events.
void refreshAfterMatchRealtime(WidgetRef ref, {required bool isWorker}) {
  refreshChatListsAfterMatch(ref, isWorker: isWorker);
  ref.invalidate(unreadInAppNotificationCountProvider);
  ref.invalidate(userInAppNotificationsProvider);
  ref.read(workerNavSeenRevisionProvider.notifier).state++;
  ref.read(employerNavSeenRevisionProvider.notifier).state++;
}
