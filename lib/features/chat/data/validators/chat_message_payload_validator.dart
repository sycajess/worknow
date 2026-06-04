import "../../domain/models/chat_message.dart";
import "../../domain/models/chat_message_type.dart";

class ChatMessagePayloadValidator {
  const ChatMessagePayloadValidator._();

  static void validate(ChatMessage message) {
    if (message.conversationId.trim().isEmpty) {
      throw ArgumentError("conversationId is required.");
    }
    if (message.senderUid.trim().isEmpty) {
      throw ArgumentError("senderUid is required.");
    }

    switch (message.type) {
      case ChatMessageType.text:
        if ((message.text ?? "").trim().isEmpty) {
          throw ArgumentError("Text message must include non-empty text.");
        }
        if (_hasAttachment(message)) {
          throw ArgumentError("Text message must not include attachments.");
        }
      case ChatMessageType.image:
      case ChatMessageType.document:
        if ((message.attachmentUrl ?? "").trim().isEmpty) {
          throw ArgumentError("Attachment message must include attachmentUrl.");
        }
        if ((message.attachmentName ?? "").trim().isEmpty) {
          throw ArgumentError("Attachment message must include attachmentName.");
        }
        if ((message.attachmentSizeBytes ?? 0) <= 0) {
          throw ArgumentError(
            "Attachment message must include positive attachmentSizeBytes.",
          );
        }
    }
  }

  static bool _hasAttachment(ChatMessage message) {
    return (message.attachmentUrl ?? "").trim().isNotEmpty ||
        (message.attachmentName ?? "").trim().isNotEmpty ||
        (message.attachmentSizeBytes ?? 0) > 0;
  }
}

