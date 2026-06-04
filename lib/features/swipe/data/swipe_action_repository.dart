import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/firestore_snapshot_watch.dart';
import '../domain/models/employer_incoming_worker_like_entry.dart';
import '../domain/models/worker_swipe_like_entry.dart';
import '../domain/swipe_action_document_id.dart';
import '../domain/worker_job_swipe_visibility.dart';

class SwipeActionRepository {
  SwipeActionRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('swipe_actions');
  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');
  CollectionReference<Map<String, dynamic>> get _workerProfilesCollection =>
      _firestore.collection('worker_profiles');
  CollectionReference<Map<String, dynamic>> get _employerProfilesCollection =>
      _firestore.collection('employer_profiles');
  CollectionReference<Map<String, dynamic>> get _jobsCollection =>
      _firestore.collection('job_postings');

  /// Stable Firestore document id for this swipe (writes, retries, diagnostics).
  static String documentIdFor({
    required String actorUid,
    required String targetUid,
    required String action,
    String? jobId,
  }) {
    final normalizedAction = action.trim().toLowerCase();
    final trimmedJobId = jobId?.trim();
    final normalizedJobId =
        trimmedJobId == null || trimmedJobId.isEmpty ? null : trimmedJobId;
    if (normalizedJobId != null) {
      return SwipeActionDocumentId.forJobDecision(
        actorUid: actorUid,
        targetUid: targetUid,
        action: normalizedAction,
        jobId: normalizedJobId,
      );
    }
    return SwipeActionDocumentId.forPassWithoutJob(
      actorUid: actorUid,
      targetUid: targetUid,
    );
  }

  Future<void> saveSwipeAction({
    required String actorUid,
    required String targetId,
    required String action,
    required String sourceScreen,
    required String inputMethod,
    String? actorRole,
    String? targetRole,
    String? jobId,
    String? idempotencyKey,
  }) async {
    final normalizedAction = action.trim().toLowerCase();
    final trimmedJobId = jobId?.trim();
    final normalizedJobId = trimmedJobId == null || trimmedJobId.isEmpty
        ? null
        : trimmedJobId;
    if (normalizedAction == 'like' && normalizedJobId == null) {
      throw ArgumentError('jobId is required for like actions.');
    }

    if (normalizedJobId != null &&
        actorRole?.trim().toLowerCase() == 'worker' &&
        !await _canSaveWorkerJobSwipe(
          actorUid: actorUid,
          jobId: normalizedJobId,
        )) {
      return;
    }

    final decisionDocId = documentIdFor(
      actorUid: actorUid,
      targetUid: targetId,
      action: normalizedAction,
      jobId: normalizedJobId,
    );

    final decisionRef = _collection.doc(decisionDocId);
    if ((await decisionRef.get()).exists) {
      return;
    }

    final normalizedTargetRole = targetRole?.trim().toLowerCase();
    final actorRef = _usersCollection.doc(actorUid);
    final targetRef = _targetProfileRef(
      targetId: targetId,
      targetRole: normalizedTargetRole,
    );
    final jobRef = normalizedJobId == null
        ? null
        : _jobsCollection.doc(normalizedJobId);

    final actorSnapshot = await actorRef.get();
    final targetSnapshot = await targetRef.get();
    final jobSnapshot = jobRef == null ? null : await jobRef.get();

    if (!actorSnapshot.exists) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'not-found',
        message: 'Actor user does not exist.',
      );
    }
    if (!targetSnapshot.exists) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'not-found',
        message: 'Target profile does not exist.',
      );
    }
    if (normalizedAction == 'like' && (jobSnapshot?.exists != true)) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'not-found',
        message: 'Job posting does not exist.',
      );
    }
    if ((await decisionRef.get()).exists) {
      return;
    }

    final actorRoleValue = _resolveRole(
      explicitRole: actorRole,
      userData: actorSnapshot.data(),
    );
    final targetRoleValue = _resolveRole(
      explicitRole: targetRole,
      userData: targetSnapshot.data(),
    );

    final payload = <String, dynamic>{
      'actorUid': actorUid,
      'targetUid': targetId,
      'actorRole': actorRoleValue,
      'targetRole': targetRoleValue,
      'action': normalizedAction,
      'jobId': normalizedJobId,
      'sourceScreen': sourceScreen,
      'inputMethod': inputMethod,
      'timestamp': FieldValue.serverTimestamp(),
      'context': <String, dynamic>{
        'surface': sourceScreen,
        'targetType': targetRoleValue == 'employer'
            ? 'employer_profile'
            : 'worker_profile',
      },
      'idempotency': <String, dynamic>{
        'documentId': decisionDocId,
        'key': decisionDocId,
        if (idempotencyKey != null &&
            idempotencyKey.trim().isNotEmpty &&
            idempotencyKey.trim() != decisionDocId)
          'legacyKey': idempotencyKey.trim(),
      },
    };

    // Avoid runTransaction — the mobile plugin can throw "Future already completed"
    // when a transaction is retried/aborted under load.
    try {
      await decisionRef.set(payload);
    } on FirebaseException catch (error) {
      if (await _treatAsExistingSwipeCommit(error, decisionRef)) {
        return;
      }
      rethrow;
    }

    await _recordAnalyticsEvent(
      normalizedAction: normalizedAction,
      actorUid: actorUid,
      actorRole: actorRole,
      targetId: targetId,
      targetRole: targetRole,
      normalizedJobId: normalizedJobId,
      sourceScreen: sourceScreen,
      inputMethod: inputMethod,
    );
  }

  /// Removes a swipe decision (used for one-step undo).
  Future<void> deleteSwipeAction({
    required String actorUid,
    required String targetId,
    required String action,
    String? jobId,
  }) async {
    final normalizedAction = action.trim().toLowerCase();
    final trimmedJobId = jobId?.trim();
    final normalizedJobId = trimmedJobId == null || trimmedJobId.isEmpty
        ? null
        : trimmedJobId;

    final decisionDocId = documentIdFor(
      actorUid: actorUid,
      targetUid: targetId,
      action: normalizedAction,
      jobId: normalizedJobId,
    );

    try {
      await _collection.doc(decisionDocId).delete();
    } on FirebaseException catch (e) {
      if (e.code == 'not-found' || e.code == 'permission-denied') {
        return;
      }
      rethrow;
    }
  }

  Future<void> _recordAnalyticsEvent({
    required String normalizedAction,
    required String actorUid,
    required String? actorRole,
    required String targetId,
    required String? targetRole,
    required String? normalizedJobId,
    required String sourceScreen,
    required String inputMethod,
  }) async {
    await _firestore.collection('analytics_events').add(<String, dynamic>{
      'eventType': normalizedAction == 'like' ? 'swipe_right' : 'swipe_left',
      'actorUid': actorUid,
      'role': actorRole?.trim().toLowerCase(),
      'targetId': targetId,
      'targetRole': targetRole?.trim().toLowerCase(),
      'jobId': normalizedJobId,
      'sourceScreen': sourceScreen,
      'inputMethod': inputMethod,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> _treatAsExistingSwipeCommit(
    FirebaseException error,
    DocumentReference<Map<String, dynamic>> decisionRef,
  ) async {
    if (error.code != 'failed-precondition' &&
        error.code != 'already-exists' &&
        error.code != 'aborted') {
      return false;
    }
    final snap = await decisionRef.get();
    return snap.exists;
  }

  Future<bool> _canSaveWorkerJobSwipe({
    required String actorUid,
    required String jobId,
  }) async {
    try {
      final snapshot = await _collection
          .where('actorUid', isEqualTo: actorUid)
          .where('jobId', isEqualTo: jobId)
          .get();
      final history = WorkerJobSwipeHistory.fromSwipeDocs(
        snapshot.docs.map((doc) => doc.data()),
      );
      return history.canSwipeJob(jobId, DateTime.now());
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' || e.code == 'failed-precondition') {
        return true;
      }
      rethrow;
    }
  }

  DocumentReference<Map<String, dynamic>> _targetProfileRef({
    required String targetId,
    required String? targetRole,
  }) {
    switch (targetRole) {
      case 'employer':
        return _employerProfilesCollection.doc(targetId);
      case 'worker':
        return _workerProfilesCollection.doc(targetId);
      default:
        return _usersCollection.doc(targetId);
    }
  }

  String _resolveRole({
    required String? explicitRole,
    required Map<String, dynamic>? userData,
  }) {
    if (explicitRole?.trim().isNotEmpty == true) {
      return explicitRole!.trim().toLowerCase();
    }
    final profileRole = userData?['role'] as String?;
    if (profileRole?.trim().isNotEmpty == true) {
      return profileRole!.trim().toLowerCase();
    }
    return 'unknown';
  }

  /// Jobs the worker swiped right on (worker is actor).
  Stream<List<WorkerSwipeLikeEntry>> watchWorkerOutgoingLikes(String workerUid) {
    final trimmed = workerUid.trim();
    if (trimmed.isEmpty) {
      return Stream.value(const <WorkerSwipeLikeEntry>[]);
    }
    return firestoreMapQuery<List<WorkerSwipeLikeEntry>>(
      query: _collection.where('actorUid', isEqualTo: trimmed),
      mapper: (snapshot) => _mapWorkerLikeEntries(
        snapshot,
        workerUid: trimmed,
        incoming: false,
      ),
      webImmediateValue: const <WorkerSwipeLikeEntry>[],
    );
  }

  /// Employers who swiped right on this worker for a job (worker is target).
  Stream<List<WorkerSwipeLikeEntry>> watchWorkerIncomingLikes(String workerUid) {
    final trimmed = workerUid.trim();
    if (trimmed.isEmpty) {
      return Stream.value(const <WorkerSwipeLikeEntry>[]);
    }
    return firestoreMapQuery<List<WorkerSwipeLikeEntry>>(
      query: _collection.where('targetUid', isEqualTo: trimmed),
      mapper: (snapshot) => _mapWorkerLikeEntries(
        snapshot,
        workerUid: trimmed,
        incoming: true,
      ),
      webImmediateValue: const <WorkerSwipeLikeEntry>[],
    );
  }

  /// Workers who swiped right on this employer's jobs (employer is target).
  Stream<List<EmployerIncomingWorkerLikeEntry>> watchEmployerIncomingWorkerLikes(
    String employerUid,
  ) {
    final trimmed = employerUid.trim();
    if (trimmed.isEmpty) {
      return Stream.value(const <EmployerIncomingWorkerLikeEntry>[]);
    }
    return firestoreMapQuery<List<EmployerIncomingWorkerLikeEntry>>(
      query: _collection.where('targetUid', isEqualTo: trimmed),
      mapper: (snapshot) => _mapEmployerIncomingWorkerLikes(
        snapshot,
        employerUid: trimmed,
      ),
      webImmediateValue: const <EmployerIncomingWorkerLikeEntry>[],
    );
  }

  List<EmployerIncomingWorkerLikeEntry> _mapEmployerIncomingWorkerLikes(
    QuerySnapshot<Map<String, dynamic>> snapshot, {
    required String employerUid,
  }) {
    final entries = <EmployerIncomingWorkerLikeEntry>[];
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final action = (data['action'] as String?)?.trim().toLowerCase();
      if (action != 'like') continue;

      final jobId = (data['jobId'] as String?)?.trim() ?? '';
      if (jobId.isEmpty) continue;

      final actorRole = (data['actorRole'] as String?)?.trim().toLowerCase();
      final targetRole = (data['targetRole'] as String?)?.trim().toLowerCase();
      if (actorRole != 'worker' || targetRole != 'employer') continue;

      final actorUid = (data['actorUid'] as String?)?.trim() ?? '';
      final targetUid = (data['targetUid'] as String?)?.trim() ?? '';
      if (actorUid.isEmpty || targetUid.isEmpty || targetUid != employerUid) {
        continue;
      }

      entries.add(
        EmployerIncomingWorkerLikeEntry(
          id: doc.id,
          workerUid: actorUid,
          employerUid: targetUid,
          jobId: jobId,
          timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
        ),
      );
    }

    entries.sort((a, b) {
      final aMs = a.timestamp?.millisecondsSinceEpoch ?? 0;
      final bMs = b.timestamp?.millisecondsSinceEpoch ?? 0;
      return bMs.compareTo(aMs);
    });
    return entries;
  }

  List<WorkerSwipeLikeEntry> _mapWorkerLikeEntries(
    QuerySnapshot<Map<String, dynamic>> snapshot, {
    required String workerUid,
    required bool incoming,
  }) {
    final entries = <WorkerSwipeLikeEntry>[];
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final action = (data['action'] as String?)?.trim().toLowerCase();
      if (action != 'like') continue;

      final jobId = (data['jobId'] as String?)?.trim() ?? '';
      if (jobId.isEmpty) continue;

      final actorRole = (data['actorRole'] as String?)?.trim().toLowerCase();
      final targetRole = (data['targetRole'] as String?)?.trim().toLowerCase();

      if (incoming) {
        if (actorRole != 'employer' || targetRole != 'worker') continue;
      } else {
        if (actorRole != 'worker' || targetRole != 'employer') continue;
        if ((data['actorUid'] as String?)?.trim() != workerUid) continue;
      }

      final actorUid = (data['actorUid'] as String?)?.trim() ?? '';
      final targetUid = (data['targetUid'] as String?)?.trim() ?? '';
      if (actorUid.isEmpty || targetUid.isEmpty) continue;

      final timestamp = (data['timestamp'] as Timestamp?)?.toDate();

      entries.add(
        WorkerSwipeLikeEntry(
          id: doc.id,
          actorUid: actorUid,
          targetUid: targetUid,
          jobId: jobId,
          timestamp: timestamp,
          isOutgoing: !incoming,
        ),
      );
    }

    entries.sort((a, b) {
      final aMs = a.timestamp?.millisecondsSinceEpoch ?? 0;
      final bMs = b.timestamp?.millisecondsSinceEpoch ?? 0;
      return bMs.compareTo(aMs);
    });
    return entries;
  }
}
