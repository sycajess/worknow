import "chat_message_type.dart";

class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.matchId,
    required this.participantUids,
    required this.createdAt,
    required this.updatedAt,
    this.workerUid,
    this.employerUid,
    this.lastMessageText,
    this.lastMessageType,
    this.lastMessageAt,
    this.lastMessageSenderUid,
    this.readMarkers = const <String, DateTime?>{},
  });

  final String id;
  final String matchId;
  final List<String> participantUids;
  final String? workerUid;
  final String? employerUid;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? lastMessageText;
  final ChatMessageType? lastMessageType;
  final DateTime? lastMessageAt;
  final String? lastMessageSenderUid;
  final Map<String, DateTime?> readMarkers;
}

