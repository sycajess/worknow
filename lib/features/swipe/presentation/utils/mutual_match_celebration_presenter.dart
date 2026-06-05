import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/match_id_utils.dart';
import '../../data/mutual_match_reciprocal_like.dart';
import '../../../employer_profile/presentation/providers/employer_profile_providers.dart';
import '../../../worker_profile/presentation/providers/worker_profile_providers.dart';
import '../models/mutual_match_celebration_hints.dart';
import 'mutual_match_celebration_from_match.dart';
import 'mutual_match_follow_up.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Runs match evaluation, unlocks chat, and shows celebration on new match.
Future<void> handleMutualMatchAfterLike({
  required WidgetRef ref,
  required bool isWorker,
  required String workerUid,
  required String employerUid,
  required String jobId,
  MutualMatchCelebrationHints? hints,
}) async {
  final authUser = ref.read(authRepositoryProvider).getCurrentUser();
  if (authUser == null) return;

  final trimmedWorker = workerUid.trim();
  final trimmedEmployer = employerUid.trim();
  final trimmedJob = jobId.trim();
  if (trimmedWorker.isEmpty || trimmedEmployer.isEmpty || trimmedJob.isEmpty) {
    return;
  }

  final pairJobKey = MatchIdUtils.computePairJobKey(
    trimmedWorker,
    trimmedEmployer,
    trimmedJob,
  );
  final matchId = MatchIdUtils.computeMatchId(pairJobKey);
  final resolvedHints = hints ?? _defaultHints(ref, isWorker: isWorker);

  final reciprocal = await hasReciprocalLikeForMatch(
    firestore: ref.read(firebaseFirestoreProvider),
    actorIsWorker: isWorker,
    workerUid: trimmedWorker,
    employerUid: trimmedEmployer,
    jobId: trimmedJob,
  );

  if (reciprocal) {
    unawaited(
      followUpMutualMatchAfterLike(
        ref: ref,
        actorUid: authUser.uid,
        workerUid: trimmedWorker,
        employerUid: trimmedEmployer,
        jobId: trimmedJob,
        isWorker: isWorker,
      ),
    );
    await presentMutualMatchCelebrationImmediate(
      ref: ref,
      matchId: matchId,
      workerUid: trimmedWorker,
      employerUid: trimmedEmployer,
      jobId: trimmedJob,
      currentUid: authUser.uid,
      isWorker: isWorker,
      hints: resolvedHints,
    );
    return;
  }

  final result = await followUpMutualMatchAfterLike(
    ref: ref,
    actorUid: authUser.uid,
    workerUid: trimmedWorker,
    employerUid: trimmedEmployer,
    jobId: trimmedJob,
    isWorker: isWorker,
  );

  if (!result.showCelebration || matchId.isEmpty) return;

  await presentMutualMatchCelebrationImmediate(
    ref: ref,
    matchId: matchId,
    workerUid: trimmedWorker,
    employerUid: trimmedEmployer,
    jobId: trimmedJob,
    currentUid: authUser.uid,
    isWorker: isWorker,
    hints: resolvedHints,
  );
}

MutualMatchCelebrationHints _defaultHints(
  WidgetRef ref, {
  required bool isWorker,
}) {
  if (isWorker) {
    final profile = ref.read(workerProfileByCurrentUserProvider).valueOrNull;
    return MutualMatchCelebrationHints(
      workerName: profile?.displayName,
      workerPhotoUrl: profile?.photoUrl,
    );
  }

  final profile = ref.read(employerProfileByCurrentUserProvider).valueOrNull;
  return MutualMatchCelebrationHints(
    companyName: profile?.companyName,
    companyLogoUrl: profile?.logoUrl,
  );
}
