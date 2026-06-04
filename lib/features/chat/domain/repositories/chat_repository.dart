import "../models/chat_conversation.dart";
import "../models/chat_message.dart";

abstract class ChatRepository {
  Stream<List<ChatConversation>> watchConversationsForUser({
    required String requesterUid,
  });

  Stream<ChatConversation?> watchConversation({
    required String conversationId,
    required String requesterUid,
  });

  Stream<List<ChatMessage>> watchMessages({
    required String conversationId,
    required String requesterUid,
    int limit = 50,
  });

  Future<ChatConversation?> fetchConversationByMatchId({
    required String matchId,
    required String requesterUid,
  });

  Future<ChatConversation> createConversationForMatch({
    required String matchId,
    required String requesterUid,
  });

  Future<void> sendMessage({
    required String conversationId,
    required String requesterUid,
    required ChatMessage message,
  });

  /// Marks the viewer as having read the thread (enables blue ticks for senders).
  Future<void> markConversationRead({
    required String conversationId,
    required String requesterUid,
  });
}

