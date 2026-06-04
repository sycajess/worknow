import 'chat_conversation_unread.dart';
import 'models/chat_conversation.dart';
import 'models/chat_message.dart';
import 'models/chat_message_receipt_state.dart';

/// Resolves tick state from conversation read markers and presence.
abstract final class ChatMessageReceiptLogic {
  static const Duration onlineThreshold = Duration(minutes: 2);

  static ChatMessageReceiptState resolve({
    required ChatMessage message,
    required String currentUid,
    required ChatConversation conversation,
    required DateTime? otherParticipantLastSeen,
  }) {
    if (message.id.startsWith('optimistic_')) {
      return ChatMessageReceiptState.sending;
    }

    final otherUid = ChatConversationUnread.otherParticipantUid(
      participantUids: conversation.participantUids,
      currentUid: currentUid,
    );
    if (otherUid.isEmpty) {
      return ChatMessageReceiptState.sent;
    }

    final readAt = ChatConversationUnread.readMarkerAt(
      readMarkers: conversation.readMarkers,
      uid: otherUid,
    );
    if (readAt != null && !readAt.isBefore(message.createdAt)) {
      return ChatMessageReceiptState.read;
    }

    final lastSeen = otherParticipantLastSeen;
    final isOnline = lastSeen != null &&
        DateTime.now().difference(lastSeen) <= onlineThreshold;
    if (isOnline) {
      return ChatMessageReceiptState.delivered;
    }

    return ChatMessageReceiptState.sent;
  }
}
