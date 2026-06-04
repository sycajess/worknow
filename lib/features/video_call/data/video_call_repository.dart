import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/firestore/firestore_get.dart';
import '../../../core/firestore/firestore_rest_write.dart';
import '../../../core/firestore/firestore_snapshot_watch.dart';
import '../../../core/firestore/firestore_web_queue.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/models/video_call_session.dart';

class VideoCallRepository {
  VideoCallRepository(this._firestore, {FirestoreRestWrite? restWrite})
      : _restWrite = restWrite ?? FirestoreRestWrite();

  final FirebaseFirestore _firestore;
  final FirestoreRestWrite _restWrite;
  static const bool _includeMetadataChanges = false;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('video_call_sessions');

  Query<Map<String, dynamic>> _latestCallQuery({
    required String conversationId,
    required String requesterUid,
  }) {
    return _collection
        .where('conversationId', isEqualTo: conversationId.trim())
        .where('participantUids', arrayContains: requesterUid.trim())
        .orderBy('updatedAt', descending: true)
        .limit(1);
  }

  Stream<VideoCallSession?> watchLatestForConversation({
    required String conversationId,
    required String requesterUid,
  }) {
    final uid = requesterUid.trim();
    final convId = conversationId.trim();
    if (uid.isEmpty || convId.isEmpty) {
      return Stream<VideoCallSession?>.value(null);
    }

    return firestoreMapQuery<VideoCallSession?>(
      query: _latestCallQuery(conversationId: convId, requesterUid: uid),
      includeMetadataChanges: _includeMetadataChanges,
      webPollInterval: const Duration(seconds: 2),
      mapper: (snapshot) {
        if (snapshot.docs.isEmpty) return null;
        return _fromDoc(snapshot.docs.first);
      },
    );
  }

  Future<VideoCallSession?> getCallById(String callId) async {
    final id = callId.trim();
    if (id.isEmpty) return null;
    final snap = await firestoreGetOnce(_collection.doc(id));
    if (!snap.exists) return null;
    return _fromDoc(snap);
  }

  Future<VideoCallSession> startCall({
    required String conversationId,
    required String matchId,
    required String callerUid,
    required String calleeUid,
    String? jobId,
    String? jobTitle,
  }) async {
    final ref = _collection.doc(
      'call_${DateTime.now().microsecondsSinceEpoch}',
    );
    final trimmedCaller = callerUid.trim();
    final trimmedCallee = calleeUid.trim();
    await firestoreRunQueued(() async {
      await ref.set({
        'conversationId': conversationId.trim(),
        'matchId': matchId.trim(),
        'callerUid': trimmedCaller,
        'calleeUid': trimmedCallee,
        'participantUids': <String>[trimmedCaller, trimmedCallee],
        'status': VideoCallSessionStatus.ringing.name,
        'jobId': jobId?.trim(),
        if (jobTitle != null && jobTitle.trim().isNotEmpty)
          'jobTitle': jobTitle.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'endedAt': null,
        'endedBy': null,
      });
    });
    final snapshot = await firestoreGetOnce(ref);
    return _fromDoc(snapshot);
  }

  Future<void> acceptCall({
    required String callId,
    required String currentUid,
  }) async {
    await _writeCallStatus(
      callId: callId,
      currentUid: currentUid,
      status: VideoCallSessionStatus.active,
      extra: <String, Object?>{
        'acceptedBy': currentUid.trim(),
        'acceptedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  Future<void> declineCall({
    required String callId,
    required String currentUid,
  }) async {
    await _writeCallStatus(
      callId: callId,
      currentUid: currentUid,
      status: VideoCallSessionStatus.declined,
      includeEndedFields: true,
    );
  }

  Future<void> endCall({
    required String callId,
    required String currentUid,
  }) async {
    await _writeCallStatus(
      callId: callId,
      currentUid: currentUid,
      status: VideoCallSessionStatus.ended,
      includeEndedFields: true,
    );
  }

  Future<void> _writeCallStatus({
    required String callId,
    required String currentUid,
    required VideoCallSessionStatus status,
    bool includeEndedFields = false,
    Map<String, Object?> extra = const <String, Object?>{},
  }) async {
    final ref = _collection.doc(callId);
    final payload = <String, Object?>{
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
      if (includeEndedFields) ...<String, Object?>{
        'endedAt': FieldValue.serverTimestamp(),
        'endedBy': currentUid.trim(),
      },
      ...extra,
    };

    if (!kIsWeb) {
      await firestoreSetMerge(ref, payload);
      return;
    }

    try {
      await firestoreUpdate(ref, payload);
    } catch (sdkError) {
      appLogger.w(
        'video_call SDK update failed, trying REST callId=$callId error=$sdkError',
      );
      await _patchCallOnWebWithExistingDoc(
        callId: callId,
        currentUid: currentUid,
        status: status,
        includeEndedFields: includeEndedFields,
        extra: extra,
      );
    }
  }

  Future<void> _patchCallOnWebWithExistingDoc({
    required String callId,
    required String currentUid,
    required VideoCallSessionStatus status,
    required bool includeEndedFields,
    required Map<String, Object?> extra,
  }) async {
    final snap = await firestoreGetOnce(_collection.doc(callId));
    if (!snap.exists) {
      throw StateError('Call session not found.');
    }
    final data = snap.data() ?? <String, dynamic>{};
    final now = DateTime.now().toUtc();
    final participantUids = _participantUidsFromData(data);

    final fields = <String, Object?>{
      'matchId': (data['matchId'] as String? ?? '').trim(),
      'conversationId': (data['conversationId'] as String? ?? '').trim(),
      'callerUid': (data['callerUid'] as String? ?? '').trim(),
      'calleeUid': (data['calleeUid'] as String? ?? '').trim(),
      'participantUids': participantUids,
      'status': status.name,
      'updatedAt': now,
      if (includeEndedFields) ...<String, Object?>{
        'endedAt': now,
        'endedBy': currentUid.trim(),
      },
    };

    for (final entry in extra.entries) {
      if (entry.value is FieldValue) {
        fields[entry.key] = now;
      } else {
        fields[entry.key] = entry.value;
      }
    }

    await _restWrite.patchFields(
      collectionId: 'video_call_sessions',
      documentId: callId,
      fields: fields,
      fieldPaths: fields.keys.toList(growable: false),
    );
  }

  List<String> _participantUidsFromData(Map<String, dynamic> data) {
    final fromList = data['participantUids'];
    if (fromList is List) {
      return fromList
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false);
    }
    final caller = (data['callerUid'] as String? ?? '').trim();
    final callee = (data['calleeUid'] as String? ?? '').trim();
    return <String>[if (caller.isNotEmpty) caller, if (callee.isNotEmpty) callee];
  }

  VideoCallSession _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return VideoCallSession(
      id: doc.id,
      conversationId: (data['conversationId'] as String? ?? '').trim(),
      matchId: (data['matchId'] as String? ?? '').trim(),
      callerUid: (data['callerUid'] as String? ?? '').trim(),
      calleeUid: (data['calleeUid'] as String? ?? '').trim(),
      status: VideoCallSessionStatus.fromValue(
        data['status'] as String? ?? VideoCallSessionStatus.ended.name,
      ),
      createdAt: _toDateTime(data['createdAt']) ?? DateTime.now(),
      updatedAt: _toDateTime(data['updatedAt']) ?? DateTime.now(),
      jobId: (data['jobId'] as String?)?.trim(),
      jobTitle: (data['jobTitle'] as String?)?.trim(),
      endedAt: _toDateTime(data['endedAt']),
      endedBy: (data['endedBy'] as String?)?.trim(),
    );
  }

  DateTime? _toDateTime(Object? raw) {
    if (raw == null) return null;
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return null;
  }
}
