import 'package:cloud_firestore/cloud_firestore.dart';

class InAppNotification {
  const InAppNotification({
    required this.id,
    required this.notificationEventId,
    required this.eventType,
    required this.title,
    required this.body,
    required this.read,
    required this.actorUid,
    required this.entity,
    required this.payload,
    required this.deepLink,
    required this.matchId,
    required this.conversationId,
    required this.createdAt,
  });

  final String id;
  final String notificationEventId;
  final String eventType;
  final String title;
  final String body;
  final bool read;
  final String? actorUid;
  final Map<String, dynamic> entity;
  final Map<String, dynamic> payload;
  final Map<String, dynamic> deepLink;
  final String? matchId;
  final String? conversationId;
  final DateTime? createdAt;

  static InAppNotification fromMap(Map<String, dynamic> map, {required String id}) {
    DateTime? createdAt;
    final raw = map['createdAt'];
    if (raw is Timestamp) {
      createdAt = raw.toDate();
    }
    return InAppNotification(
      id: id,
      notificationEventId: map['notificationEventId'] as String? ?? '',
      eventType: map['eventType'] as String? ?? '',
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      read: map['read'] as bool? ?? false,
      actorUid: map['actorUid'] as String?,
      entity: Map<String, dynamic>.from(map['entity'] as Map? ?? const {}),
      payload: Map<String, dynamic>.from(map['payload'] as Map? ?? const {}),
      deepLink: Map<String, dynamic>.from(map['deepLink'] as Map? ?? const {}),
      matchId: map['matchId'] as String?,
      conversationId: map['conversationId'] as String?,
      createdAt: createdAt,
    );
  }
}

