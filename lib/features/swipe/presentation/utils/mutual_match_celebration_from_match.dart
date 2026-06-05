import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../models/mutual_match_celebration_hints.dart';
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
  MutualMatchCelebrationHints? hints,
}) async {
  if (matchId.trim().isEmpty) return;

  unawaited(
    ensureChatUnlockedForMatchDoc(
      ref: ref,
      matchId: matchId,
      currentUid: currentUid,
    ),
  );

  await _showCelebration(
    ref: ref,
    matchId: matchId,
    isWorker: isWorker,
    workerUid: workerUid,
    employerUid: employerUid,
    jobId: jobId,
    hints: hints,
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
      ),
    );
    await _notifyFirstLikerOfMatch(
      ref: ref,
      isWorker: isWorker,
      workerUid: workerUid,
      employerUid: employerUid,
      jobId: jobId,
    );
    return;
  }

  unawaited(
    ensureChatUnlockedForMatchDoc(
      ref: ref,
      matchId: matchId,
      currentUid: currentUid,
    ),
  );

  await _showCelebration(
    ref: ref,
    matchId: matchId,
    isWorker: isWorker,
    workerUid: workerUid,
    employerUid: employerUid,
    jobId: jobId,
  );
}

Future<void> _showCelebration({
  required WidgetRef ref,
  required String matchId,
  required bool isWorker,
  required String workerUid,
  required String employerUid,
  required String jobId,
  MutualMatchCelebrationHints? hints,
}) async {
  final navContext = appNavigatorKey.currentContext;
  if (navContext == null || !navContext.mounted) return;

  final firestore = ref.read(firebaseFirestoreProvider);
  final labels = await _resolveLabels(
    firestore: firestore,
    isWorker: isWorker,
    workerUid: workerUid,
    employerUid: employerUid,
    jobId: jobId,
    hints: hints,
  );

  if (!navContext.mounted) return;

  await showMutualMatchCelebration(
    navContext,
    matchId: matchId,
    isWorker: isWorker,
    chatUnlocked: true,
    leftImageUrl: labels.leftImageUrl,
    rightImageUrl: labels.rightImageUrl,
    leftLabel: labels.leftLabel,
    rightLabel: labels.rightLabel,
    subtitle: labels.subtitle,
  );
}

Future<void> _notifyFirstLikerOfMatch({
  required WidgetRef ref,
  required bool isWorker,
  required String workerUid,
  required String employerUid,
  required String jobId,
}) async {
  final navContext = appNavigatorKey.currentContext;
  if (navContext == null || !navContext.mounted) return;

  final firestore = ref.read(firebaseFirestoreProvider);
  final labels = await _resolveLabels(
    firestore: firestore,
    isWorker: isWorker,
    workerUid: workerUid,
    employerUid: employerUid,
    jobId: jobId,
  );

  if (!navContext.mounted) return;

  final message = isWorker
      ? 'New match with ${labels.rightLabel}! Open Chat to say hello.'
      : 'New match with ${labels.leftLabel}! Open Chat to reach out.';
  navContext.showWorkNowSnackBar(
    message,
    variant: WorkNowSnackBarVariant.success,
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

Future<_MatchCelebrationLabels> _resolveLabels({
  required FirebaseFirestore firestore,
  required bool isWorker,
  required String workerUid,
  required String employerUid,
  required String jobId,
  MutualMatchCelebrationHints? hints,
}) async {
  final hintLabels = _labelsFromHints(isWorker: isWorker, hints: hints);
  if (_labelsComplete(hintLabels)) {
    return hintLabels;
  }

  final workerRef = firestore.collection('worker_profiles').doc(workerUid);
  final employerRef = firestore.collection('employer_profiles').doc(employerUid);
  final jobRef = firestore.collection('job_postings').doc(jobId);

  List<DocumentSnapshot<Map<String, dynamic>>> snaps;
  try {
    snaps = await Future.wait([
      workerRef.get(const GetOptions(source: Source.cache)),
      employerRef.get(const GetOptions(source: Source.cache)),
      jobRef.get(const GetOptions(source: Source.cache)),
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

  final workerName = _nonEmpty(hints?.workerName) ??
      _workerDisplayName(workerData);
  final companyName = _nonEmpty(hints?.companyName) ??
      _nonEmpty(employerData['companyName'] as String?) ??
      'Company';
  final jobTitle = _nonEmpty(hints?.jobTitle) ??
      _nonEmpty(jobData['title'] as String?);
  final workerPhoto = _nonEmpty(hints?.workerPhotoUrl) ??
      _nonEmpty(workerData['photoUrl'] as String?);
  final employerLogo = _nonEmpty(hints?.companyLogoUrl) ??
      _nonEmpty(employerData['logoUrl'] as String?);
  final jobImage = _nonEmpty(jobData['imageUrl'] as String?);

  if (isWorker) {
    return _MatchCelebrationLabels(
      leftImageUrl: workerPhoto,
      rightImageUrl: employerLogo ?? jobImage,
      leftLabel: workerName,
      rightLabel: companyName,
      subtitle: 'You and $companyName are interested — start the conversation.',
    );
  }

  return _MatchCelebrationLabels(
    leftImageUrl: workerPhoto,
    rightImageUrl: employerLogo,
    leftLabel: workerName,
    rightLabel: companyName,
    subtitle: jobTitle != null
        ? 'You and $workerName matched on $jobTitle.'
        : 'You and $workerName matched on this role.',
  );
}

_MatchCelebrationLabels _labelsFromHints({
  required bool isWorker,
  MutualMatchCelebrationHints? hints,
}) {
  if (hints == null) {
    return _fallbackLabels(isWorker: isWorker);
  }

  final workerName = _nonEmpty(hints.workerName) ??
      (isWorker ? 'You' : 'Worker');
  final companyName = _nonEmpty(hints.companyName) ?? 'Company';
  final jobTitle = _nonEmpty(hints.jobTitle);
  final workerPhoto = _nonEmpty(hints.workerPhotoUrl);
  final companyPhoto = _nonEmpty(hints.companyLogoUrl);

  if (isWorker) {
    return _MatchCelebrationLabels(
      leftImageUrl: workerPhoto,
      rightImageUrl: companyPhoto,
      leftLabel: workerName,
      rightLabel: companyName,
      subtitle: 'You and $companyName are interested — start the conversation.',
    );
  }

  return _MatchCelebrationLabels(
    leftImageUrl: workerPhoto,
    rightImageUrl: companyPhoto,
    leftLabel: workerName,
    rightLabel: companyName,
    subtitle: jobTitle != null
        ? 'You and $workerName matched on $jobTitle.'
        : 'You and $workerName matched on this role.',
  );
}

bool _labelsComplete(_MatchCelebrationLabels labels) {
  return labels.leftLabel.trim().isNotEmpty &&
      labels.rightLabel.trim().isNotEmpty &&
      labels.leftLabel != 'Worker' &&
      labels.rightLabel != 'Company' &&
      labels.leftLabel != 'New match' &&
      labels.rightLabel != 'Your company';
}

_MatchCelebrationLabels _fallbackLabels({required bool isWorker}) {
  if (isWorker) {
    return const _MatchCelebrationLabels(
      leftImageUrl: null,
      rightImageUrl: null,
      leftLabel: 'You',
      rightLabel: 'Company',
      subtitle: "It's a match! Say hello while the moment is fresh.",
    );
  }
  return const _MatchCelebrationLabels(
    leftImageUrl: null,
    rightImageUrl: null,
    leftLabel: 'Worker',
    rightLabel: 'Company',
    subtitle: "It's a match! Reach out and keep the momentum going.",
  );
}

String _workerDisplayName(Map<String, dynamic> workerData) {
  final legacy = _nonEmpty(workerData['name'] as String?);
  if (legacy != null) return legacy;

  final first = _nonEmpty(workerData['firstName'] as String?) ?? '';
  final last = _nonEmpty(workerData['lastName'] as String?) ?? '';
  if (first.isNotEmpty && last.isNotEmpty) return '$first $last';
  if (first.isNotEmpty) return first;
  return 'Worker';
}

String? _nonEmpty(String? value) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}
