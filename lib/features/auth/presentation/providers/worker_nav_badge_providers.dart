import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../chat/data/chat_conversations_watch.dart';
import '../../../chat/domain/chat_conversation_unread.dart';
import '../../../chat/domain/models/chat_conversation.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../contracts_payroll/domain/models/shift_log.dart';
import '../../../contracts_payroll/presentation/providers/contracts_payroll_providers.dart';
import '../../../swipe/domain/models/worker_swipe_like_entry.dart';
import '../../../swipe/presentation/providers/worker_likes_providers.dart';
import '../../../../core/nav/worker_nav_seen_store.dart';
import 'auth_providers.dart';

final workerNavSeenRevisionProvider = StateProvider<int>((ref) => 0);

void _bumpWorkerNavSeenRevision(WidgetRef ref) {
  ref.read(workerNavSeenRevisionProvider.notifier).state++;
}

final workerChatConversationsProvider =
    StreamProvider.autoDispose<List<ChatConversation>>((ref) {
  final user = ref.watch(authStateChangesProvider).valueOrNull;
  if (user == null) {
    return Stream<List<ChatConversation>>.value(const []);
  }
  return watchConversationsWithCache(
    repository: ref.watch(chatRepositoryProvider),
    requesterUid: user.uid,
  );
});

int workerIncomingLikesBadgeCount({
  required List<WorkerSwipeLikeEntry> likes,
  required DateTime? seenAt,
}) {
  if (likes.isEmpty) return 0;
  if (seenAt == null) return likes.length;
  return likes.where((entry) {
    final at = entry.timestamp;
    if (at == null) return false;
    return at.isAfter(seenAt);
  }).length;
}

int workerChatNavBadgeCount({
  required List<ChatConversation> conversations,
  required String uid,
}) {
  return ChatConversationUnread.countUnreadConversations(
    conversations: conversations,
    currentUid: uid,
  );
}

int workerWorkNavBadgeCount({
  required List<ShiftLog> shifts,
  required DateTime? tabSeenAt,
}) {
  return shifts.where((shift) {
    if (shift.shiftStatus != ShiftWorkStatus.started) return false;
    return tabSeenAt == null || shift.updatedAt.isAfter(tabSeenAt);
  }).length;
}

final workerIncomingLikesBadgeCountProvider = Provider<int>((ref) {
  ref.watch(workerNavSeenRevisionProvider);
  ref.watch(workerNavSeenStoreChangesProvider);
  final uid = ref.watch(authStateChangesProvider).valueOrNull?.uid;
  if (uid == null) return 0;
  final likes = ref.watch(workerIncomingLikesProvider).valueOrNull ??
      const <WorkerSwipeLikeEntry>[];
  return workerIncomingLikesBadgeCount(
    likes: likes,
    seenAt: WorkerNavSeenStore.instance.incomingLikesSeenAt(uid),
  );
});

final workerChatNavBadgeCountProvider = Provider<int>((ref) {
  ref.watch(workerNavSeenRevisionProvider);
  ref.watch(workerNavSeenStoreChangesProvider);
  final uid = ref.watch(authStateChangesProvider).valueOrNull?.uid;
  if (uid == null) return 0;
  final conversations =
      ref.watch(workerChatConversationsProvider).valueOrNull ??
      const <ChatConversation>[];
  return workerChatNavBadgeCount(
    conversations: conversations,
    uid: uid,
  );
});

final workerWorkNavBadgeCountProvider = Provider<int>((ref) {
  ref.watch(workerNavSeenRevisionProvider);
  ref.watch(workerNavSeenStoreChangesProvider);
  final uid = ref.watch(authStateChangesProvider).valueOrNull?.uid;
  if (uid == null) return 0;
  final shifts =
      ref.watch(workerShiftLogsProvider).valueOrNull ?? const <ShiftLog>[];
  return workerWorkNavBadgeCount(
    shifts: shifts,
    tabSeenAt: WorkerNavSeenStore.instance.workTabSeenAt(uid),
  );
});

/// Rebuild badge providers when seen watermarks change.
final workerNavSeenStoreChangesProvider = StreamProvider<void>((ref) {
  return WorkerNavSeenStore.instance.changes;
});

void markWorkerIncomingLikesSeen(WidgetRef ref) {
  final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
  if (uid == null) return;
  final likes =
      ref.read(workerIncomingLikesProvider).valueOrNull ??
      const <WorkerSwipeLikeEntry>[];
  final latest = likes
      .map((e) => e.timestamp)
      .whereType<DateTime>()
      .fold<DateTime?>(
        null,
        (prev, next) => prev == null || next.isAfter(prev) ? next : prev,
      );
  WorkerNavSeenStore.instance.markIncomingLikesSeen(
    uid,
    latest ?? DateTime.now(),
  );
  _bumpWorkerNavSeenRevision(ref);
}

void markWorkerChatTabSeen(WidgetRef ref) {
  final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
  if (uid == null) return;
  final conversations =
      ref.read(workerChatConversationsProvider).valueOrNull ??
      const <ChatConversation>[];
  final latest = conversations
      .map((c) => c.lastMessageAt ?? c.updatedAt)
      .fold<DateTime?>(
        null,
        (prev, next) => prev == null || next.isAfter(prev) ? next : prev,
      );
  WorkerNavSeenStore.instance.markChatTabSeen(uid, latest ?? DateTime.now());
  _bumpWorkerNavSeenRevision(ref);
}

void markWorkerWorkTabSeen(WidgetRef ref) {
  final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
  if (uid == null) return;
  final shifts =
      ref.read(workerShiftLogsProvider).valueOrNull ?? const <ShiftLog>[];
  final latest = shifts
      .where((s) => s.shiftStatus == ShiftWorkStatus.started)
      .map((s) => s.updatedAt)
      .fold<DateTime?>(
        null,
        (prev, next) => prev == null || next.isAfter(prev) ? next : prev,
      );
  WorkerNavSeenStore.instance.markWorkTabSeen(uid, latest ?? DateTime.now());
  _bumpWorkerNavSeenRevision(ref);
}
