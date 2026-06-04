import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/models/app_user_role.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../../core/sync/action_sync.dart';
import '../models/swipe_discovery_mode.dart';
import '../models/swipe_deck_undo_entry.dart';
import '../models/swipe_profile_card_item.dart';
import '../providers/swipe_action_providers.dart';
import '../widgets/swipe_card_stack.dart';

/// Persists swipe decisions to Firestore (gestures and icon buttons share this path).
class SwipeDecisionPersistence {
  SwipeDecisionPersistence._();

  static Future<void> save({
    required WidgetRef ref,
    required SwipeDiscoveryMode mode,
    required SwipeProfileCardItem card,
    required SwipeDecision decision,
    required SwipeInputMethod method,
    String? targetUid,
    String? jobId,
  }) async {
    final authUser = ref.read(authRepositoryProvider).getCurrentUser();
    if (authUser == null) return;

    final swipeRepo = ref.read(swipeActionRepositoryProvider);
    final sync = ref.read(actionSyncControllerProvider.notifier);

    final isWorkerJob = mode == SwipeDiscoveryMode.workerJobs;
    final resolvedTarget = (targetUid ?? card.subjectUid ?? '').trim();
    if (resolvedTarget.isEmpty && decision == SwipeDecision.like) return;

    final actorRole = isWorkerJob
        ? AppUserRole.worker.value
        : AppUserRole.employer.value;
    final targetRole = isWorkerJob
        ? AppUserRole.employer.value
        : AppUserRole.worker.value;
    final resolvedJobId = isWorkerJob ? card.id.trim() : jobId?.trim();
    final screen = isWorkerJob ? 'worker_job_swipe' : 'employer_worker_swipe';

    Future<void> saveSwipe() {
      return swipeRepo.saveSwipeAction(
        actorUid: authUser.uid,
        targetId: isWorkerJob ? resolvedTarget : card.id.trim(),
        actorRole: actorRole,
        targetRole: targetRole,
        action: decision.name,
        sourceScreen: screen,
        inputMethod: method.name,
        jobId: resolvedJobId,
      );
    }

    try {
      await sync.runWithRetry(saveSwipe);
    } catch (_) {
      await sync.enqueue(
        label: '${screen}_${decision.name}_${card.id}',
        action: saveSwipe,
      );
      rethrow;
    }
  }

  static Future<void> revert({
    required WidgetRef ref,
    required SwipeDiscoveryMode mode,
    required SwipeDeckUndoEntry undo,
  }) async {
    final authUser = ref.read(authRepositoryProvider).getCurrentUser();
    if (authUser == null) return;

    final isWorkerJob = mode == SwipeDiscoveryMode.workerJobs;
    final targetId = isWorkerJob
        ? (undo.targetUid ?? undo.card.subjectUid ?? '').trim()
        : undo.card.id.trim();
    if (targetId.isEmpty) return;

    final jobId = isWorkerJob ? undo.card.id.trim() : undo.jobId?.trim();

    await ref.read(swipeActionRepositoryProvider).deleteSwipeAction(
          actorUid: authUser.uid,
          targetId: targetId,
          action: undo.decision.name,
          jobId: jobId,
        );

  }
}
