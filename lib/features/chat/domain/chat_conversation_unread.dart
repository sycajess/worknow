import 'models/chat_conversation.dart';

/// Unread / preview helpers from the signed-in user's perspective.
abstract final class ChatConversationUnread {
  static String normalizeUid(String uid) => uid.trim();

  static bool uidEquals(String? a, String? b) =>
      normalizeUid(a ?? '') == normalizeUid(b ?? '');

  static String otherParticipantUid({
    required List<String> participantUids,
    required String currentUid,
  }) {
    final normalizedCurrent = normalizeUid(currentUid);
    for (final uid in participantUids) {
      final trimmed = normalizeUid(uid);
      if (trimmed.isNotEmpty && trimmed != normalizedCurrent) {
        return trimmed;
      }
    }
    return '';
  }

  static DateTime? readMarkerAt({
    required Map<String, DateTime?> readMarkers,
    required String uid,
  }) {
    final normalized = normalizeUid(uid);
    if (normalized.isEmpty) return null;
    final direct = readMarkers[normalized];
    if (direct != null) return direct;
    for (final entry in readMarkers.entries) {
      if (uidEquals(entry.key, normalized)) return entry.value;
    }
    return null;
  }

  /// True when the latest message in the thread was sent by someone else.
  static bool isLastMessageInbound({
    required ChatConversation conversation,
    required String currentUid,
  }) {
    final lastAt = conversation.lastMessageAt;
    if (lastAt == null || conversation.lastMessageText == null) {
      return false;
    }

    final sender = conversation.lastMessageSenderUid;
    if (sender != null && sender.trim().isNotEmpty) {
      return !uidEquals(sender, currentUid);
    }

    // Legacy threads: if my read marker is at/after the last message, treat as caught up.
    final myReadAt = readMarkerAt(
      readMarkers: conversation.readMarkers,
      uid: currentUid,
    );
    if (myReadAt != null && !myReadAt.isBefore(lastAt)) {
      return false;
    }
    return true;
  }

  /// Unread inbound messages only (not own sends, not empty match rows).
  static bool hasUnreadInbound({
    required ChatConversation conversation,
    required String currentUid,
  }) {
    if (!isLastMessageInbound(
      conversation: conversation,
      currentUid: currentUid,
    )) {
      return false;
    }

    final lastAt = conversation.lastMessageAt;
    if (lastAt == null) return false;

    final myReadAt = readMarkerAt(
      readMarkers: conversation.readMarkers,
      uid: currentUid,
    );
    if (myReadAt == null) return true;
    return myReadAt.isBefore(lastAt);
  }

  static int countUnreadConversations({
    required List<ChatConversation> conversations,
    required String currentUid,
  }) {
    return conversations
        .where(
          (c) => hasUnreadInbound(conversation: c, currentUid: currentUid),
        )
        .length;
  }

  /// Match threads with no messages yet (shown in "New matches" row).
  static bool isNewMatchThread({required ChatConversation conversation}) {
    return conversation.lastMessageText == null;
  }

  static int countNewMatchThreads({
    required List<ChatConversation> conversations,
    required DateTime? tabSeenAt,
  }) {
    return conversations.where((conversation) {
      if (!isNewMatchThread(conversation: conversation)) return false;
      if (tabSeenAt == null) return true;
      return conversation.updatedAt.isAfter(tabSeenAt);
    }).length;
  }

  static int countChatTabBadge({
    required List<ChatConversation> conversations,
    required String currentUid,
    required DateTime? tabSeenAt,
  }) {
    return countUnreadConversations(
          conversations: conversations,
          currentUid: currentUid,
        ) +
        countNewMatchThreads(
          conversations: conversations,
          tabSeenAt: tabSeenAt,
        );
  }

  static String previewForList({
    required ChatConversation conversation,
    required String currentUid,
    required String messagePreview,
  }) {
    final trimmed = messagePreview.trim();
    if (trimmed.isEmpty) return trimmed;
    if (isLastMessageInbound(
      conversation: conversation,
      currentUid: currentUid,
    )) {
      return trimmed;
    }
    return 'You: $trimmed';
  }
}
