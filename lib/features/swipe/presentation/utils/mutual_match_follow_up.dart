import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/match_id_utils.dart';
import '../models/mutual_match_follow_up_result.dart';
import '../providers/mutual_match_providers.dart';
import 'mutual_match_chat_refresh.dart';
/// Runs backend match evaluation, then waits for chat unlock.
Future<MutualMatchFollowUpResult> followUpMutualMatchAfterLike({
  required WidgetRef ref,
  required String actorUid,
  required String workerUid,
  required String employerUid,
  required String jobId,
  required bool isWorker,
}) async {
  final evaluator = ref.read(mutualMatchEvaluatorProvider);
  final matchUnlock = ref.read(mutualMatchChatUnlockProvider);

  final trimmedJob = jobId.trim();
  final trimmedWorker = workerUid.trim();
  final trimmedEmployer = employerUid.trim();
  if (trimmedJob.isEmpty || trimmedWorker.isEmpty || trimmedEmployer.isEmpty) {
    return MutualMatchFollowUpResult.none;
  }

  final pairJobKey = MatchIdUtils.computePairJobKey(
    trimmedWorker,
    trimmedEmployer,
    trimmedJob,
  );
  final matchId = MatchIdUtils.computeMatchId(pairJobKey);

  final outcome = await evaluator.evaluateOutcome(
    workerUid: trimmedWorker,
    employerUid: trimmedEmployer,
    jobId: trimmedJob,
    triggeredByUid: actorUid.trim(),
  );

  if (outcome != 'created' && outcome != 'already_exists') {
    return MutualMatchFollowUpResult.none;
  }

  refreshChatListsAfterMatch(ref, isWorker: isWorker);
  unawaited(
    matchUnlock.ensureChatUnlockedForMatch(
      matchId: matchId,
      requesterUid: actorUid.trim(),
    ).then((_) => refreshChatListsAfterMatch(ref, isWorker: isWorker)),
  );

  return MutualMatchFollowUpResult(
    showCelebration: outcome == 'created',
    matchId: matchId,
    chatUnlocked: true,
  );
}
