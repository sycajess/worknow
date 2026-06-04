import "chat_message_type.dart";

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderUid,
    required this.type,
    required this.createdAt,
    this.text,
    this.attachmentUrl,
    this.attachmentName,
    this.attachmentSizeBytes,
  });

  final String id;
  final String conversationId;
  final String senderUid;
  final ChatMessageType type;
  final DateTime createdAt;
  final String? text;
  final String? attachmentUrl;
  final String? attachmentName;
  final int? attachmentSizeBytes;
}

