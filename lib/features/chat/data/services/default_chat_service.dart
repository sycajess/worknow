import "../../domain/models/chat_message.dart";
import "../../domain/models/chat_conversation.dart";
import "../../domain/models/chat_message_type.dart";
import "../../domain/repositories/chat_repository.dart";
import "../../domain/services/chat_service.dart";
import "../validators/chat_message_payload_validator.dart";

class DefaultChatService implements ChatService {
  DefaultChatService(this._repository);

  final ChatRepository _repository;

  @override
  Future<ChatConversation> createConversationForMatch({
    required String matchId,
    required String requesterUid,
  }) {
    return _repository.createConversationForMatch(
      matchId: matchId,
      requesterUid: requesterUid,
    );
  }

  @override
  Future<void> sendTextMessage({
    required String conversationId,
    required String senderUid,
    required String text,
  }) {
    final trimmedSender = senderUid.trim();
    final message = ChatMessage(
      id: _createMessageId(trimmedSender),
      conversationId: conversationId.trim(),
      senderUid: trimmedSender,
      type: ChatMessageType.text,
      text: text,
      createdAt: DateTime.now(),
    );
    ChatMessagePayloadValidator.validate(message);
    return _repository.sendMessage(
      conversationId: conversationId.trim(),
      requesterUid: trimmedSender,
      message: message,
    );
  }

  @override
  Future<void> sendAttachmentMessage({
    required String conversationId,
    required String senderUid,
    required ChatMessageType type,
    required String attachmentUrl,
    required String attachmentName,
    required int attachmentSizeBytes,
    String? text,
  }) {
    final trimmedSender = senderUid.trim();
    final message = ChatMessage(
      id: _createMessageId(trimmedSender),
      conversationId: conversationId.trim(),
      senderUid: trimmedSender,
      type: type,
      text: text,
      attachmentUrl: attachmentUrl,
      attachmentName: attachmentName,
      attachmentSizeBytes: attachmentSizeBytes,
      createdAt: DateTime.now(),
    );
    ChatMessagePayloadValidator.validate(message);
    return _repository.sendMessage(
      conversationId: conversationId.trim(),
      requesterUid: trimmedSender,
      message: message,
    );
  }

  String _createMessageId(String senderUid) {
    final millis = DateTime.now().millisecondsSinceEpoch;
    final safeUid = senderUid.trim().toLowerCase().replaceAll(RegExp(r"[^a-z0-9]+"), "_");
    return "msg_${safeUid}_$millis";
  }
}

