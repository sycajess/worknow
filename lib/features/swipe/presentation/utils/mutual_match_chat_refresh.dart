import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/providers/employer_nav_badge_providers.dart';
import '../../../auth/presentation/providers/worker_nav_badge_providers.dart';
import '../../../chat/data/chat_conversations_list_cache.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../notifications/data/in_app_notifications_list_cache.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';

/// Bumped when a mutual match unlocks chat so [ChatListPage] rebinds its stream.
final chatConversationsRefreshSignalProvider = StateProvider<int>((ref) => 0);

Timer? _matchRefreshDebounceTimer;

void _scheduleDebouncedMatchRefresh(void Function() action) {
  _matchRefreshDebounceTimer?.cancel();
  _matchRefreshDebounceTimer = Timer(const Duration(milliseconds: 450), action);
}

/// Forces chat list streams to reload after a mutual match unlocks chat.
void refreshChatListsAfterMatch(WidgetRef ref) {
  final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid.trim();
  if (uid == null || uid.isEmpty) return;

  ChatConversationsListCache.instance.clearForUser(uid);
  ref.read(chatConversationsRefreshSignalProvider.notifier).state++;
  ref.invalidate(chatConversationsProvider);
}

void _refreshAfterMatchRealtimeNow(WidgetRef ref) {
  refreshChatListsAfterMatch(ref);
  final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid.trim();
  if (uid != null && uid.isNotEmpty) {
    InAppNotificationsListCache.instance.clearForUser(uid);
  }
  ref.invalidate(userInAppNotificationsProvider);
  ref.read(workerNavSeenRevisionProvider.notifier).state++;
  ref.read(employerNavSeenRevisionProvider.notifier).state++;
}

/// Chat list + notification bell after match/conversation realtime events.
void refreshAfterMatchRealtime(WidgetRef ref) {
  _scheduleDebouncedMatchRefresh(() => _refreshAfterMatchRealtimeNow(ref));
}
