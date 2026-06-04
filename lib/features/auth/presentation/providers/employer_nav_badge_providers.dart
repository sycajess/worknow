import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../chat/data/chat_conversations_watch.dart';
import '../../../chat/domain/models/chat_conversation.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../contracts_payroll/domain/models/shift_log.dart';
import '../../../contracts_payroll/presentation/providers/contracts_payroll_providers.dart';
import '../../../swipe/domain/models/employer_incoming_worker_like_entry.dart';
import '../../../swipe/presentation/providers/employer_likes_providers.dart';
import '../../../../core/nav/employer_nav_seen_store.dart';
import 'auth_providers.dart';
import 'worker_nav_badge_providers.dart';

final employerNavSeenRevisionProvider = StateProvider<int>((ref) => 0);

void _bumpEmployerNavSeenRevision(WidgetRef ref) {
  ref.read(employerNavSeenRevisionProvider.notifier).state++;
}

final employerChatConversationsProvider =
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

int employerIncomingWorkerLikesBadgeCount({
  required List<EmployerIncomingWorkerLikeEntry> likes,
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

final employerIncomingWorkerLikesBadgeCountProvider = Provider<int>((ref) {
  ref.watch(employerNavSeenRevisionProvider);
  ref.watch(employerNavSeenStoreChangesProvider);
  final uid = ref.watch(authStateChangesProvider).valueOrNull?.uid;
  if (uid == null) return 0;
  final likes = ref.watch(employerIncomingWorkerLikesProvider).valueOrNull ??
      const <EmployerIncomingWorkerLikeEntry>[];
  return employerIncomingWorkerLikesBadgeCount(
    likes: likes,
    seenAt: EmployerNavSeenStore.instance.talentLikesSeenAt(uid),
  );
});

final employerChatNavBadgeCountProvider = Provider<int>((ref) {
  ref.watch(employerNavSeenRevisionProvider);
  ref.watch(employerNavSeenStoreChangesProvider);
  final uid = ref.watch(authStateChangesProvider).valueOrNull?.uid;
  if (uid == null) return 0;
  final conversations =
      ref.watch(employerChatConversationsProvider).valueOrNull ??
      const <ChatConversation>[];
  return workerChatNavBadgeCount(
    conversations: conversations,
    uid: uid,
  );
});

final employerShiftsNavBadgeCountProvider = Provider<int>((ref) {
  ref.watch(employerNavSeenRevisionProvider);
  ref.watch(employerNavSeenStoreChangesProvider);
  final uid = ref.watch(authStateChangesProvider).valueOrNull?.uid;
  if (uid == null) return 0;
  final shifts =
      ref.watch(employerShiftLogsProvider).valueOrNull ?? const <ShiftLog>[];
  return workerWorkNavBadgeCount(
    shifts: shifts,
    tabSeenAt: EmployerNavSeenStore.instance.shiftsTabSeenAt(uid),
  );
});

final employerNavSeenStoreChangesProvider = StreamProvider<void>((ref) {
  return EmployerNavSeenStore.instance.changes;
});

void markEmployerTalentLikesSeen(WidgetRef ref) {
  final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
  if (uid == null) return;
  final likes =
      ref.read(employerIncomingWorkerLikesProvider).valueOrNull ??
      const <EmployerIncomingWorkerLikeEntry>[];
  final latest = likes
      .map((e) => e.timestamp)
      .whereType<DateTime>()
      .fold<DateTime?>(
        null,
        (prev, next) => prev == null || next.isAfter(prev) ? next : prev,
      );
  EmployerNavSeenStore.instance.markTalentLikesSeen(
    uid,
    latest ?? DateTime.now(),
  );
  _bumpEmployerNavSeenRevision(ref);
}

void markEmployerChatTabSeen(WidgetRef ref) {
  final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
  if (uid == null) return;
  final conversations =
      ref.read(employerChatConversationsProvider).valueOrNull ??
      const <ChatConversation>[];
  final latest = conversations
      .map((c) => c.lastMessageAt ?? c.updatedAt)
      .fold<DateTime?>(
        null,
        (prev, next) => prev == null || next.isAfter(prev) ? next : prev,
      );
  EmployerNavSeenStore.instance.markChatTabSeen(uid, latest ?? DateTime.now());
  _bumpEmployerNavSeenRevision(ref);
}

void markEmployerShiftsTabSeen(WidgetRef ref) {
  final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
  if (uid == null) return;
  final shifts =
      ref.read(employerShiftLogsProvider).valueOrNull ?? const <ShiftLog>[];
  final latest = shifts
      .where((s) => s.shiftStatus == ShiftWorkStatus.started)
      .map((s) => s.updatedAt)
      .fold<DateTime?>(
        null,
        (prev, next) => prev == null || next.isAfter(prev) ? next : prev,
      );
  EmployerNavSeenStore.instance.markShiftsTabSeen(uid, latest ?? DateTime.now());
  _bumpEmployerNavSeenRevision(ref);
}
