import "../models/chat_conversation.dart";
import "../models/chat_message_type.dart";

abstract class ChatService {
  Future<ChatConversation> createConversationForMatch({
    required String matchId,
    required String requesterUid,
  });

  Future<void> sendTextMessage({
    required String conversationId,
    required String senderUid,
    required String text,
  });

  Future<void> sendAttachmentMessage({
    required String conversationId,
    required String senderUid,
    required ChatMessageType type,
    required String attachmentUrl,
    required String attachmentName,
    required int attachmentSizeBytes,
    String? text,
  });
}

