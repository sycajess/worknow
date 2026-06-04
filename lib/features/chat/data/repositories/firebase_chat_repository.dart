import "package:cloud_firestore/cloud_firestore.dart";

import "../../../../core/firestore/firestore_snapshot_watch.dart";
import "../../../../core/logging/app_logger.dart";
import "../../../../core/perf/query_latency_tracker.dart";
import "../../domain/models/chat_conversation.dart";
import "../../domain/models/chat_message.dart";
import "../../domain/repositories/chat_repository.dart";
import "../mappers/chat_mapper.dart";
import "../validators/chat_message_payload_validator.dart";
import "../watch_conversations_for_user.dart";

class FirebaseChatRepository implements ChatRepository {
  FirebaseChatRepository(this._firestore);

  final FirebaseFirestore _firestore;
  static const bool _includeMetadataChanges = false;
  static const GetOptions _readOptions = GetOptions(
    source: Source.serverAndCache,
  );
  static const Set<String> _eligibleMatchStatuses = <String>{
    "confirmed",
    "chat_unlocked",
    "pending_chat_unlock",
  };

  CollectionReference<Map<String, dynamic>> get _conversationsCollection =>
      _firestore.collection("conversations");
  CollectionReference<Map<String, dynamic>> get _matchesCollection =>
      _firestore.collection("matches");

  CollectionReference<Map<String, dynamic>> _messagesCollection(
    String conversationId,
  ) {
    return _conversationsCollection.doc(conversationId).collection("messages");
  }

  @override
  Stream<List<ChatConversation>> watchConversationsForUser({
    required String requesterUid,
  }) {
    final uid = requesterUid.trim();
    return watchConversationsForUserMerged(
      firestore: _firestore,
      requesterUid: uid,
      includeMetadataChanges: _includeMetadataChanges,
    ).handleError((Object error, StackTrace stackTrace) {
      appLogger.e(
        'chat_list query failed for uid=$uid',
        error: error,
        stackTrace: stackTrace,
      );
      throw error;
    });
  }

  @override
  Stream<ChatConversation?> watchConversation({
    required String conversationId,
    required String requesterUid,
  }) {
    return firestoreMapDocument<ChatConversation?>(
      ref: _conversationsCollection.doc(conversationId),
      includeMetadataChanges: _includeMetadataChanges,
      mapper: (snapshot) {
        final data = snapshot.data();
        if (data == null) return null;
        _ensureParticipantAccess(
          participantUids: _toParticipantUids(data["participantUids"]),
          requesterUid: requesterUid,
        );
        return ChatMapper.conversationFromMap(data, id: snapshot.id);
      },
    );
  }

  @override
  Stream<List<ChatMessage>> watchMessages({
    required String conversationId,
    required String requesterUid,
    int limit = 50,
  }) {
    var loggedFirstSnapshot = false;
    final watchStartedAt = DateTime.now();
    final messagesStream = firestoreMapQuery<List<ChatMessage>>(
      query: _messagesCollection(conversationId)
          .orderBy("createdAt", descending: true)
          .limit(limit),
      includeMetadataChanges: _includeMetadataChanges,
      mapper: (snapshot) {
        if (!loggedFirstSnapshot) {
          loggedFirstSnapshot = true;
          final ms = DateTime.now().difference(watchStartedAt).inMilliseconds;
          QueryLatencyTracker.instance.recordChatFirstSnapshotMs(ms);
          appLogger.i(
            "chat_messages_first_snapshot conv=$conversationId ms=$ms "
            "fromCache=${snapshot.metadata.isFromCache} "
            "pendingWrites=${snapshot.metadata.hasPendingWrites}",
          );
        }
        return snapshot.docs
            .map((doc) => ChatMapper.messageFromMap(doc.data(), id: doc.id))
            .toList(growable: false);
      },
    );
    return Stream<void>.fromFuture(
      _assertConversationAccess(
        conversationId: conversationId,
        requesterUid: requesterUid,
      ),
    ).asyncExpand((_) => messagesStream);
  }

  @override
  Future<ChatConversation?> fetchConversationByMatchId({
    required String matchId,
    required String requesterUid,
  }) async {
    final querySnapshot = await _conversationsCollection
        .where("matchId", isEqualTo: matchId)
        .limit(1)
        .get(_readOptions);
    if (querySnapshot.docs.isEmpty) {
      return null;
    }
    final doc = querySnapshot.docs.first;
    final data = doc.data();
    _ensureParticipantAccess(
      participantUids: _toParticipantUids(data["participantUids"]),
      requesterUid: requesterUid,
    );
    return ChatMapper.conversationFromMap(data, id: doc.id);
  }

  @override
  Future<ChatConversation> createConversationForMatch({
    required String matchId,
    required String requesterUid,
  }) async {
    final conversationId = _conversationIdFromMatchId(matchId);
    final conversationRef = _conversationsCollection.doc(conversationId);
    final matchRef = _matchesCollection.doc(matchId);

    await _firestore.runTransaction((transaction) async {
      final matchSnapshot = await transaction.get(matchRef);
      if (!matchSnapshot.exists) {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "not-found",
          message: "Match does not exist.",
        );
      }

      final matchData = matchSnapshot.data() ?? <String, dynamic>{};
      final status = (matchData["status"] as String? ?? "")
          .trim()
          .toLowerCase();
      if (!_eligibleMatchStatuses.contains(status)) {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "failed-precondition",
          message:
              "Conversation can only be created for an eligible match status.",
        );
      }

      final participantUids = _toParticipantUids(matchData["participantUids"]);
      _ensureParticipantAccess(
        participantUids: participantUids,
        requesterUid: requesterUid,
      );

      final workerUid = (matchData["workerUid"] as String? ?? "").trim();
      final employerUid = (matchData["employerUid"] as String? ?? "").trim();
      final normalizedParticipants = <String>{
        ...participantUids.map((uid) => uid.trim()),
        if (workerUid.isNotEmpty) workerUid,
        if (employerUid.isNotEmpty) employerUid,
      }.where((uid) => uid.isNotEmpty).toList(growable: false);

      final existingConversation = await transaction.get(conversationRef);
      if (existingConversation.exists) {
        final existingMatchId =
            existingConversation.data()?["matchId"] as String? ?? "";
        if (existingMatchId != matchId) {
          throw FirebaseException(
            plugin: "cloud_firestore",
            code: "already-exists",
            message: "Conversation id collision detected for another match.",
          );
        }
        transaction.set(
          conversationRef,
          <String, dynamic>{
            "id": conversationId,
            "matchId": matchId,
            "participantUids": normalizedParticipants,
            "workerUid": workerUid,
            "employerUid": employerUid,
            "updatedAt": FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        return;
      }

      transaction.set(conversationRef, <String, dynamic>{
        "id": conversationId,
        "matchId": matchId,
        "participantUids": normalizedParticipants,
        "workerUid": workerUid,
        "employerUid": employerUid,
        "readMarkers": <String, dynamic>{
          for (final uid in normalizedParticipants) uid: null,
        },
        "createdAt": FieldValue.serverTimestamp(),
        "updatedAt": FieldValue.serverTimestamp(),
      });
    });

    final createdSnapshot = await conversationRef.get(_readOptions);
    final data = createdSnapshot.data();
    if (data == null) {
      throw FirebaseException(
        plugin: "cloud_firestore",
        code: "internal",
        message: "Conversation creation failed.",
      );
    }
    return ChatMapper.conversationFromMap(data, id: createdSnapshot.id);
  }

  @override
  Future<void> sendMessage({
    required String conversationId,
    required String requesterUid,
    required ChatMessage message,
  }) async {
    ChatMessagePayloadValidator.validate(message);
    final trimmedRequester = requesterUid.trim();
    final trimmedSender = message.senderUid.trim();
    if (trimmedRequester != trimmedSender) {
      throw FirebaseException(
        plugin: "cloud_firestore",
        code: "permission-denied",
        message: "requesterUid must match message senderUid.",
      );
    }
    final trimmedConversationId = conversationId.trim();
    final messageRef =
        _messagesCollection(trimmedConversationId).doc(message.id);
    final conversationRef =
        _conversationsCollection.doc(trimmedConversationId);

    await _firestore.runTransaction((transaction) async {
      final conversationSnapshot = await transaction.get(conversationRef);
      if (!conversationSnapshot.exists) {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "not-found",
          message: "Conversation does not exist.",
        );
      }
      final participantUids = _toParticipantUids(
        conversationSnapshot.data()?["participantUids"],
      );
      final conversationData = conversationSnapshot.data() ?? <String, dynamic>{};
      _ensureParticipantAccess(
        participantUids: participantUids,
        requesterUid: trimmedRequester,
        workerUid: conversationData['workerUid'] as String?,
        employerUid: conversationData['employerUid'] as String?,
      );

      final normalizedMessage = ChatMessage(
        id: message.id,
        conversationId: message.conversationId.trim(),
        senderUid: trimmedSender,
        type: message.type,
        text: message.text,
        attachmentUrl: message.attachmentUrl,
        attachmentName: message.attachmentName,
        attachmentSizeBytes: message.attachmentSizeBytes,
        createdAt: message.createdAt,
      );
      transaction.set(messageRef, ChatMapper.messageToMap(normalizedMessage));
      transaction.set(conversationRef, <String, dynamic>{
        "updatedAt": FieldValue.serverTimestamp(),
        "lastMessageAt": FieldValue.serverTimestamp(),
        "lastMessageType": message.type.value,
        "lastMessageText": message.type.name == "text"
            ? message.text?.trim()
            : message.attachmentName,
        "lastMessageSenderUid": trimmedSender,
        "readMarkers.$trimmedSender": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  @override
  Future<void> markConversationRead({
    required String conversationId,
    required String requesterUid,
  }) async {
    final trimmedConversationId = conversationId.trim();
    final trimmedRequesterUid = requesterUid.trim();
    if (trimmedConversationId.isEmpty || trimmedRequesterUid.isEmpty) {
      return;
    }

    final conversationRef =
        _conversationsCollection.doc(trimmedConversationId);
    final snapshot = await conversationRef.get(_readOptions);
    if (!snapshot.exists) return;

    final conversationData = snapshot.data() ?? <String, dynamic>{};
    final participantUids = _toParticipantUids(conversationData['participantUids']);
    _ensureParticipantAccess(
      participantUids: participantUids,
      requesterUid: trimmedRequesterUid,
      workerUid: conversationData['workerUid'] as String?,
      employerUid: conversationData['employerUid'] as String?,
    );

    await conversationRef.set(
      <String, dynamic>{
        'readMarkers.$trimmedRequesterUid': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  List<String> _toParticipantUids(Object? raw) {
    return (raw as List<dynamic>? ?? const <dynamic>[])
        .whereType<String>()
        .toList(growable: false);
  }

  void _ensureParticipantAccess({
    required List<String> participantUids,
    required String requesterUid,
    String? workerUid,
    String? employerUid,
  }) {
    final normalizedRequesterUid = requesterUid.trim();
    final inParticipantList = participantUids
        .map((uid) => uid.trim())
        .contains(normalizedRequesterUid);
    if (inParticipantList) return;
    if (workerUid?.trim() == normalizedRequesterUid) return;
    if (employerUid?.trim() == normalizedRequesterUid) return;
    throw FirebaseException(
      plugin: "cloud_firestore",
      code: "permission-denied",
      message: "Requester is not a participant in this conversation.",
    );
  }

  String _conversationIdFromMatchId(String matchId) {
    final normalized = matchId
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r"[^a-z0-9]+"), "_")
        .replaceAll(RegExp(r"_+"), "_")
        .replaceAll(RegExp(r"^_+|_+$"), "");
    return "conversation_$normalized";
  }

  Future<void> _assertConversationAccess({
    required String conversationId,
    required String requesterUid,
  }) async {
    final snapshot = await _conversationsCollection
        .doc(conversationId)
        .get(_readOptions);
    if (!snapshot.exists) {
      throw FirebaseException(
        plugin: "cloud_firestore",
        code: "not-found",
        message: "Conversation does not exist.",
      );
    }
    _ensureParticipantAccess(
      participantUids: _toParticipantUids(snapshot.data()?["participantUids"]),
      requesterUid: requesterUid,
    );
  }
}
