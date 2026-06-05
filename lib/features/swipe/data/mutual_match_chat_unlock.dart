import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../chat/data/chat_conversations_list_cache.dart';
import '../../chat/domain/repositories/chat_repository.dart';
import '../domain/match_id_utils.dart';

/// Ensures the signed-in user can open chat after a mutual match (both likers).
///
/// Waits for the Cloud Function–created match, then for an existing conversation
/// or creates one locally so the first and second liker get the same unlock path.
class MutualMatchChatUnlock {
  MutualMatchChatUnlock({
    required FirebaseFirestore firestore,
    required ChatRepository chatRepository,
    FirebaseFunctions? functions,
  })  : _firestore = firestore,
        _chatRepository = chatRepository,
        _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFirestore _firestore;
  final ChatRepository _chatRepository;
  final FirebaseFunctions _functions;

  static const Duration _unlockWait = Duration(seconds: 60);
  static const Duration _pollInterval = Duration(milliseconds: 200);
  static final Map<String, Future<bool>> _inFlightUnlocks =
      <String, Future<bool>>{};

  /// Legacy entry: resolves [matchId] from participant uids + job.
  Future<bool> tryUnlock({
    required String actorUid,
    required String otherUid,
    required String jobId,
  }) async {
    final trimmedJobId = jobId.trim();
    final trimmedActor = actorUid.trim();
    final trimmedOther = otherUid.trim();
    if (trimmedJobId.isEmpty || trimmedActor.isEmpty || trimmedOther.isEmpty) {
      return false;
    }

    final pairJobKey = MatchIdUtils.computePairJobKey(
      trimmedActor,
      trimmedOther,
      trimmedJobId,
    );
    final matchId = MatchIdUtils.computeMatchId(pairJobKey);
    return ensureChatUnlockedForMatch(
      matchId: matchId,
      requesterUid: trimmedActor,
    );
  }

  /// Waits for match + conversation, creating the conversation if the backend has not yet.
  Future<bool> ensureChatUnlockedForMatch({
    required String matchId,
    required String requesterUid,
  }) async {
    final trimmedMatchId = matchId.trim();
    final trimmedRequester = requesterUid.trim();
    if (trimmedMatchId.isEmpty || trimmedRequester.isEmpty) return false;

    final inFlightKey = '$trimmedMatchId::$trimmedRequester';
    final existing = _inFlightUnlocks[inFlightKey];
    if (existing != null) {
      return existing;
    }

    final unlockFuture = _ensureChatUnlockedForMatchImpl(
      matchId: trimmedMatchId,
      requesterUid: trimmedRequester,
    );
    _inFlightUnlocks[inFlightKey] = unlockFuture;
    try {
      return await unlockFuture;
    } finally {
      if (identical(_inFlightUnlocks[inFlightKey], unlockFuture)) {
        _inFlightUnlocks.remove(inFlightKey);
      }
    }
  }

  Future<bool> _ensureChatUnlockedForMatchImpl({
    required String matchId,
    required String requesterUid,
  }) async {
    final matchRef = _firestore.collection('matches').doc(matchId);
    final conversationId =
        MatchIdUtils.conversationDocumentIdFromMatchId(matchId);
    final conversationRef =
        _firestore.collection('conversations').doc(conversationId);

    final existingConversation = await conversationRef.get();
    if (existingConversation.exists) {
      _clearCacheFor(requesterUid);
      return true;
    }

    final deadline = DateTime.now().add(_unlockWait);

    while (DateTime.now().isBefore(deadline)) {
      final matchSnap = await matchRef.get();
      if (!matchSnap.exists) {
        await Future<void>.delayed(_pollInterval);
        continue;
      }

      final conversationSnap = await conversationRef.get();
      if (conversationSnap.exists) {
        _clearCacheFor(requesterUid);
        return true;
      }

      try {
        await _chatRepository.createConversationForMatch(
          matchId: matchId,
          requesterUid: requesterUid,
        );
        _clearCacheFor(requesterUid);
        return true;
      } on FirebaseException catch (error) {
        if (error.code == 'already-exists') {
          _clearCacheFor(requesterUid);
          return true;
        }
        if (error.code == 'permission-denied') {
          final repaired = await _repairConversationViaCallable(
            matchId: matchId,
          );
          if (repaired) {
            _clearCacheFor(requesterUid);
            return true;
          }
        }
        final retryable = error.code == 'failed-precondition' ||
            error.code == 'not-found' ||
            error.code == 'unavailable';
        if (retryable) {
          await Future<void>.delayed(_pollInterval);
          continue;
        }
        rethrow;
      }
    }

    final lastConversation = await conversationRef.get();
    if (lastConversation.exists) {
      _clearCacheFor(requesterUid);
      return true;
    }
    return false;
  }

  void _clearCacheFor(String uid) {
    ChatConversationsListCache.instance.clearForUser(uid);
  }

  Future<bool> _repairConversationViaCallable({required String matchId}) async {
    try {
      final callable = _functions.httpsCallable(
        'repairConversationForMatch',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 15)),
      );
      await callable.call<Map<String, dynamic>>(<String, dynamic>{
        'matchId': matchId,
      });
      return true;
    } on FirebaseFunctionsException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
