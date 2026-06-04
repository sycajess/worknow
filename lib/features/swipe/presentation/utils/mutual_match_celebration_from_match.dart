import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/routing/app_router.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../widgets/mutual_match_celebration_overlay.dart';
import 'mutual_match_chat_unlock_handler.dart';

/// Instant celebration when the current user completes a mutual match (e.g. after like).
Future<void> presentMutualMatchCelebrationImmediate({
  required WidgetRef ref,
  required String matchId,
  required String workerUid,
  required String employerUid,
  required String jobId,
  required String currentUid,
  required bool isWorker,
}) async {
  if (matchId.trim().isEmpty) return;

  unawaited(
    ensureChatUnlockedForMatchDoc(
      ref: ref,
      matchId: matchId,
      currentUid: currentUid,
      isWorker: isWorker,
    ),
  );

  _showCelebration(
    ref: ref,
    matchId: matchId,
    isWorker: isWorker,
    workerUid: workerUid,
    employerUid: employerUid,
    jobId: jobId,
    preferCache: true,
  );
}

/// From Firestore listener — celebration only for [matches.matchedByUid].
Future<void> presentMutualMatchCelebrationForMatchDoc({
  required WidgetRef ref,
  required DocumentSnapshot<Map<String, dynamic>> matchDoc,
  required String currentUid,
  required bool isWorker,
}) async {
  final matchId = matchDoc.id.trim();
  if (matchId.isEmpty) return;

  final data = matchDoc.data() ?? <String, dynamic>{};
  final workerUid = (data['workerUid'] as String? ?? '').trim();
  final employerUid = (data['employerUid'] as String? ?? '').trim();
  final jobId = (data['jobId'] as String? ?? '').trim();
  if (workerUid.isEmpty || employerUid.isEmpty || jobId.isEmpty) {
    return;
  }

  if (!shouldShowMatchCelebrationForDoc(
    matchDoc: matchDoc,
    currentUid: currentUid,
  )) {
    unawaited(
      ensureChatUnlockedForMatchDoc(
        ref: ref,
        matchId: matchId,
        currentUid: currentUid,
        isWorker: isWorker,
      ),
    );
    return;
  }

  unawaited(
    ensureChatUnlockedForMatchDoc(
      ref: ref,
      matchId: matchId,
      currentUid: currentUid,
      isWorker: isWorker,
    ),
  );

  _showCelebration(
    ref: ref,
    matchId: matchId,
    isWorker: isWorker,
    workerUid: workerUid,
    employerUid: employerUid,
    jobId: jobId,
    preferCache: false,
  );
}

void _showCelebration({
  required WidgetRef ref,
  required String matchId,
  required bool isWorker,
  required String workerUid,
  required String employerUid,
  required String jobId,
  required bool preferCache,
}) async {
  final navContext = appNavigatorKey.currentContext;
  if (navContext == null || !navContext.mounted) return;

  final placeholder = _placeholderLabels(isWorker: isWorker);

  unawaited(
    showMutualMatchCelebration(
      navContext,
      matchId: matchId,
      isWorker: isWorker,
      chatUnlocked: true,
      leftImageUrl: placeholder.leftImageUrl,
      rightImageUrl: placeholder.rightImageUrl,
      leftLabel: placeholder.leftLabel,
      rightLabel: placeholder.rightLabel,
      subtitle: placeholder.subtitle,
    ),
  );

  final firestore = ref.read(firebaseFirestoreProvider);
  unawaited(
    _resolveLabels(
      firestore: firestore,
      isWorker: isWorker,
      workerUid: workerUid,
      employerUid: employerUid,
      jobId: jobId,
      preferCache: preferCache,
    ),
  );
}

class _MatchCelebrationLabels {
  const _MatchCelebrationLabels({
    required this.leftImageUrl,
    required this.rightImageUrl,
    required this.leftLabel,
    required this.rightLabel,
    required this.subtitle,
  });

  final String? leftImageUrl;
  final String? rightImageUrl;
  final String leftLabel;
  final String rightLabel;
  final String subtitle;
}

_MatchCelebrationLabels _placeholderLabels({required bool isWorker}) {
  if (isWorker) {
    return const _MatchCelebrationLabels(
      leftImageUrl: null,
      rightImageUrl: null,
      leftLabel: 'You',
      rightLabel: 'New match',
      subtitle: "It's a match! Say hello while the moment is fresh.",
    );
  }
  return const _MatchCelebrationLabels(
    leftImageUrl: null,
    rightImageUrl: null,
    leftLabel: 'New match',
    rightLabel: 'Your company',
    subtitle: "It's a match! Reach out and keep the momentum going.",
  );
}

Future<_MatchCelebrationLabels> _resolveLabels({
  required FirebaseFirestore firestore,
  required bool isWorker,
  required String workerUid,
  required String employerUid,
  required String jobId,
  required bool preferCache,
}) async {
  final workerRef = firestore.collection('worker_profiles').doc(workerUid);
  final employerRef = firestore.collection('employer_profiles').doc(employerUid);
  final jobRef = firestore.collection('job_postings').doc(jobId);

  List<DocumentSnapshot<Map<String, dynamic>>> snaps;
  try {
    snaps = await Future.wait([
      preferCache
          ? workerRef.get(const GetOptions(source: Source.cache))
          : workerRef.get(),
      preferCache
          ? employerRef.get(const GetOptions(source: Source.cache))
          : employerRef.get(),
      preferCache
          ? jobRef.get(const GetOptions(source: Source.cache))
          : jobRef.get(),
    ]);
  } catch (_) {
    snaps = await Future.wait([
      workerRef.get(),
      employerRef.get(),
      jobRef.get(),
    ]);
  }

  final workerData = snaps[0].data() ?? <String, dynamic>{};
  final employerData = snaps[1].data() ?? <String, dynamic>{};
  final jobData = snaps[2].data() ?? <String, dynamic>{};

  final workerName =
      (workerData['displayName'] as String? ?? '').trim().isNotEmpty
          ? (workerData['displayName'] as String).trim()
          : 'Worker';
  final companyName =
      (employerData['companyName'] as String? ?? '').trim().isNotEmpty
          ? (employerData['companyName'] as String).trim()
          : 'Employer';
  final jobTitle = (jobData['title'] as String? ?? '').trim();
  final workerPhoto = (workerData['photoUrl'] as String? ?? '').trim();
  final employerLogo = (employerData['logoUrl'] as String? ?? '').trim();
  final jobImage = (jobData['imageUrl'] as String? ?? '').trim();

  if (isWorker) {
    return _MatchCelebrationLabels(
      leftImageUrl: workerPhoto.isEmpty ? null : workerPhoto,
      rightImageUrl: employerLogo.isNotEmpty
          ? employerLogo
          : (jobImage.isEmpty ? null : jobImage),
      leftLabel: workerName,
      rightLabel: companyName,
      subtitle: 'You and $companyName are interested — start the conversation.',
    );
  }

  return _MatchCelebrationLabels(
    leftImageUrl: workerPhoto.isEmpty ? null : workerPhoto,
    rightImageUrl: employerLogo.isEmpty ? null : employerLogo,
    leftLabel: workerName,
    rightLabel: companyName,
    subtitle: jobTitle.isNotEmpty
        ? 'You and $workerName matched on $jobTitle.'
        : 'You and $workerName matched on this role.',
  );
}
