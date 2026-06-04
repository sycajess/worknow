import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../features/swipe/domain/match_id_utils.dart';
import '../../features/swipe/domain/swipe_action_document_id.dart';
import '../logging/app_logger.dart';

/// Verbose Firestore/auth diagnostics for web console (filter: `WorkNow DEBUG`).
///
/// Only runs in debug builds (`kDebugMode`). Call from chat list, chat repo, or swipe.
class FirestoreDebugProbe {
  FirestoreDebugProbe._();

  static const String _tag = '[WorkNow DEBUG]';

  static void log(String message) {
    if (!kDebugMode) return;
    debugPrint('$_tag $message');
    appLogger.i('$_tag $message');
  }

  static String _firebaseError(Object error) {
    if (error is FirebaseException) {
      return 'FirebaseException(code=${error.code}, message=${error.message})';
    }
    return error.toString();
  }

  static Future<void> _probe(
    String label,
    Future<void> Function() run,
  ) async {
    try {
      await run();
      log('PROBE OK: $label');
    } catch (error, stackTrace) {
      log('PROBE FAIL: $label → ${_firebaseError(error)}');
      appLogger.e('$_tag stack for $label', error: error, stackTrace: stackTrace);
    }
  }

  /// Chat list / conversation access — run when the list fails or on chat tab open.
  static Future<void> diagnoseChatAccess({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
    required String requesterUid,
    Object? triggerError,
    bool runConversationQueries = false,
  }) async {
    if (!kDebugMode) return;

    log('─── CHAT DIAGNOSTICS START ───');
    if (triggerError != null) {
      log('trigger: ${_firebaseError(triggerError)}');
    }

    final user = auth.currentUser;
    log(
      'auth.currentUser: uid=${user?.uid ?? "null"} '
      'email=${user?.email ?? "null"} '
      'anonymous=${user?.isAnonymous ?? "n/a"}',
    );
    log('requesterUid(arg): $requesterUid');
    log(
      'uid match: ${user?.uid == requesterUid.trim() ? "yes" : "NO — app may be using stale uid"}',
    );
    log('firebase projectId: ${Firebase.app().options.projectId}');
    log('firestore databaseId: default (from firebaseFirestoreProvider)');

    await _probe('auth.getIdToken()', () async {
      final token = await user?.getIdToken();
      log(
        'idToken: ${token == null ? "null" : "present (${token.length} chars)"}',
      );
    });

    final uid = requesterUid.trim();
    await _probe('users/$uid read (rules: isSelf)', () async {
      final snap = await firestore.collection('users').doc(uid).get();
      log(
        'users/$uid exists=${snap.exists} role=${snap.data()?['role']}',
      );
    });

    // Avoid extra conversation .get() / .where() here — they race the chat list
    // snapshot listener on web and can trigger FIRESTORE INTERNAL ASSERTION errors.
    // Only run conversation probes when explicitly requested (e.g. after swipe).
    if (runConversationQueries) {
      await _probe(
        'conversations list (array-contains participantUids)',
        () async {
          final snap = await firestore
              .collection('conversations')
              .where('participantUids', arrayContains: uid)
              .limit(10)
              .get(const GetOptions(source: Source.server));
          log('conversations list count=${snap.size}');
          for (final doc in snap.docs) {
            final participants = doc.data()['participantUids'];
            log(
              '  doc=${doc.id} participantUids=$participants '
              'workerUid=${doc.data()['workerUid']} employerUid=${doc.data()['employerUid']}',
            );
          }
        },
      );
    } else {
      log(
        'skipped conversation queries (avoid racing active chat_list listener)',
      );
    }

    log('─── CHAT DIAGNOSTICS END ───');
  }

  /// After a like swipe — explains missing match vs missing chat.
  static Future<void> diagnoseMutualMatch({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
    required String actorUid,
    required String otherUid,
    required String jobId,
    required String actorRole,
    Object? swipeSaveError,
  }) async {
    if (!kDebugMode) return;

    final workerUid = actorRole == 'worker' ? actorUid.trim() : otherUid.trim();
    final employerUid =
        actorRole == 'employer' ? actorUid.trim() : otherUid.trim();
    final trimmedJobId = jobId.trim();

    log('─── MUTUAL MATCH DIAGNOSTICS START ───');
    if (swipeSaveError != null) {
      log('swipe save error: ${_firebaseError(swipeSaveError)}');
    }
    log(
      'actor=$actorUid role=$actorRole | worker=$workerUid employer=$employerUid jobId=$trimmedJobId',
    );
    log('auth.uid=${auth.currentUser?.uid} project=${Firebase.app().options.projectId}');

    final pairJobKey = MatchIdUtils.computePairJobKey(
      workerUid,
      employerUid,
      trimmedJobId,
    );
    final matchId = MatchIdUtils.computeMatchId(pairJobKey);
    final conversationId =
        MatchIdUtils.conversationDocumentIdFromMatchId(matchId);
    log('expected matchId=$matchId');
    log('expected conversationId=$conversationId');

    final workerLikeDocId = SwipeActionDocumentId.forJobDecision(
      actorUid: workerUid,
      targetUid: employerUid,
      action: 'like',
      jobId: trimmedJobId,
    );
    final employerLikeDocId = SwipeActionDocumentId.forJobDecision(
      actorUid: employerUid,
      targetUid: workerUid,
      action: 'like',
      jobId: trimmedJobId,
    );
    log('expected worker swipe doc: swipe_actions/$workerLikeDocId');
    log('expected employer swipe doc: swipe_actions/$employerLikeDocId');

    await _probe('worker like swipe doc', () async {
      final snap =
          await firestore.collection('swipe_actions').doc(workerLikeDocId).get();
      log('worker like exists=${snap.exists} data=${snap.data()}');
    });

    await _probe('employer like swipe doc', () async {
      final snap = await firestore
          .collection('swipe_actions')
          .doc(employerLikeDocId)
          .get();
      log('employer like exists=${snap.exists} data=${snap.data()}');
    });

    await _probe('matches/$matchId read', () async {
      final snap = await firestore.collection('matches').doc(matchId).get();
      log(
        'match exists=${snap.exists} status=${snap.data()?['status']} '
        'participantUids=${snap.data()?['participantUids']}',
      );
    });

    await _probe('conversations/$conversationId direct read', () async {
      final snap =
          await firestore.collection('conversations').doc(conversationId).get();
      log(
        'conversation exists=${snap.exists} '
        'participantUids=${snap.data()?['participantUids']}',
      );
    });

    await _probe('conversations list for actor', () async {
      final snap = await firestore
          .collection('conversations')
          .where('participantUids', arrayContains: actorUid.trim())
          .limit(5)
          .get(const GetOptions(source: Source.server));
      log('actor conversation list count=${snap.size}');
    });

    log(
      'If worker+employer like docs exist but match does not: Cloud Function '
      'evaluateMutualMatchOnSwipeLike may not have run (check Functions logs).',
    );
    log('─── MUTUAL MATCH DIAGNOSTICS END ───');
  }
}
