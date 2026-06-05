import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/swipe_action_document_id.dart';

/// True when the other party already liked before this swipe completed the pair.
Future<bool> hasReciprocalLikeForMatch({
  required FirebaseFirestore firestore,
  required bool actorIsWorker,
  required String workerUid,
  required String employerUid,
  required String jobId,
}) async {
  final trimmedWorker = workerUid.trim();
  final trimmedEmployer = employerUid.trim();
  final trimmedJob = jobId.trim();
  if (trimmedWorker.isEmpty ||
      trimmedEmployer.isEmpty ||
      trimmedJob.isEmpty) {
    return false;
  }

  final otherPartyDocId = actorIsWorker
      ? SwipeActionDocumentId.forJobDecision(
          actorUid: trimmedEmployer,
          targetUid: trimmedWorker,
          action: 'like',
          jobId: trimmedJob,
        )
      : SwipeActionDocumentId.forJobDecision(
          actorUid: trimmedWorker,
          targetUid: trimmedEmployer,
          action: 'like',
          jobId: trimmedJob,
        );

  final snap =
      await firestore.collection('swipe_actions').doc(otherPartyDocId).get();
  return snap.exists;
}
