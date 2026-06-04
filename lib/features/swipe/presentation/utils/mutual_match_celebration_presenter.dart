import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import 'mutual_match_celebration_from_match.dart';
import 'mutual_match_follow_up.dart';

/// Runs match evaluation, unlocks chat, and shows celebration immediately on new match.
Future<void> handleMutualMatchAfterLike({
  required WidgetRef ref,
  required bool isWorker,
  required String workerUid,
  required String employerUid,
  required String jobId,
}) async {
  final authUser = ref.read(authRepositoryProvider).getCurrentUser();
  if (authUser == null) return;

  final result = await followUpMutualMatchAfterLike(
    ref: ref,
    actorUid: authUser.uid,
    workerUid: workerUid,
    employerUid: employerUid,
    jobId: jobId,
    isWorker: isWorker,
  );

  final matchId = result.matchId?.trim() ?? '';
  if (!result.showCelebration || matchId.isEmpty) return;

  presentMutualMatchCelebrationImmediate(
    ref: ref,
    matchId: matchId,
    workerUid: workerUid.trim(),
    employerUid: employerUid.trim(),
    jobId: jobId.trim(),
    currentUid: authUser.uid,
    isWorker: isWorker,
  );
}
