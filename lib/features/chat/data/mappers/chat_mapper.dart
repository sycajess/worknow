import "package:cloud_firestore/cloud_firestore.dart";

import "../../domain/chat_conversation_unread.dart";
import "../../domain/models/chat_conversation.dart";
import "../../domain/models/chat_message.dart";
import "../../domain/models/chat_message_type.dart";

class ChatMapper {
  const ChatMapper._();

  static Map<String, dynamic> conversationToMap(ChatConversation conversation) {
    return <String, dynamic>{
      "id": conversation.id,
      "matchId": conversation.matchId,
      "participantUids": conversation.participantUids,
      "createdAt": Timestamp.fromDate(conversation.createdAt),
      "updatedAt": Timestamp.fromDate(conversation.updatedAt),
      "lastMessageText": conversation.lastMessageText,
      "lastMessageType": conversation.lastMessageType?.value,
      "lastMessageAt": _toTimestamp(conversation.lastMessageAt),
      "lastMessageSenderUid": conversation.lastMessageSenderUid,
      "readMarkers": conversation.readMarkers.map(
        (uid, dateTime) => MapEntry(uid, _toTimestamp(dateTime)),
      ),
    };
  }

  static ChatConversation conversationFromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final readMarkersMap = (map["readMarkers"] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    return ChatConversation(
      id: id,
      matchId: map["matchId"] as String? ?? "",
      participantUids:
          (map["participantUids"] as List<dynamic>? ?? const <dynamic>[])
              .whereType<String>()
              .toList(growable: false),
      workerUid: map["workerUid"] as String?,
      employerUid: map["employerUid"] as String?,
      createdAt: _toDateTime(map["createdAt"]),
      updatedAt: _toDateTime(map["updatedAt"]),
      lastMessageText: map["lastMessageText"] as String?,
      lastMessageType: _toMessageType(map["lastMessageType"]),
      lastMessageAt: _toNullableDateTime(map["lastMessageAt"]),
      lastMessageSenderUid: _trimString(map["lastMessageSenderUid"]),
      readMarkers: readMarkersMap.map(
        (uid, value) => MapEntry(
          ChatConversationUnread.normalizeUid(uid),
          _toNullableDateTime(value),
        ),
      ),
    );
  }

  static Map<String, dynamic> messageToMap(ChatMessage message) {
    return <String, dynamic>{
      "id": message.id,
      "conversationId": message.conversationId,
      "senderUid": ChatConversationUnread.normalizeUid(message.senderUid),
      "type": message.type.value,
      "text": message.text,
      "attachmentUrl": message.attachmentUrl,
      "attachmentName": message.attachmentName,
      "attachmentSizeBytes": message.attachmentSizeBytes,
      "createdAt": Timestamp.fromDate(message.createdAt),
    };
  }

  static ChatMessage messageFromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    return ChatMessage(
      id: id,
      conversationId: map["conversationId"] as String? ?? "",
      senderUid: ChatConversationUnread.normalizeUid(_readSenderUid(map)),
      type: ChatMessageType.fromValue(map["type"] as String? ?? "text"),
      text: map["text"] as String?,
      attachmentUrl: map["attachmentUrl"] as String?,
      attachmentName: map["attachmentName"] as String?,
      attachmentSizeBytes: map["attachmentSizeBytes"] as int?,
      createdAt: _toDateTime(map["createdAt"]),
    );
  }

  static Timestamp? _toTimestamp(DateTime? value) {
    if (value == null) return null;
    return Timestamp.fromDate(value);
  }

  static ChatMessageType? _toMessageType(Object? raw) {
    if (raw is! String || raw.isEmpty) {
      return null;
    }
    return ChatMessageType.fromValue(raw);
  }

  static DateTime _toDateTime(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return DateTime.now();
  }

  static DateTime? _toNullableDateTime(Object? raw) {
    if (raw == null) return null;
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return null;
  }

  static String? _trimString(Object? raw) {
    final value = (raw as String? ?? '').trim();
    return value.isEmpty ? null : value;
  }

  static String _readSenderUid(Map<String, dynamic> map) {
    for (final key in ['senderUid', 'sender_uid', 'senderId', 'sender']) {
      final value = map[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return '';
  }
}

