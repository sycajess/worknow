/// Builds stable notification event keys / doc ids for scheduling (idempotent writes).
abstract final class ScheduleNotificationEventKey {
  static String entityIdFromPayload(
    Map<String, dynamic> payload,
    String fallbackMatchId,
  ) {
    final appointmentId = (payload['appointmentId'] as String?)?.trim();
    if (appointmentId != null && appointmentId.isNotEmpty) {
      return appointmentId;
    }
    final proposalId = (payload['proposalId'] as String?)?.trim();
    if (proposalId != null && proposalId.isNotEmpty) {
      return proposalId;
    }
    return fallbackMatchId.trim();
  }

  static String idempotencyKey({
    required String eventType,
    required String matchId,
    required String entityId,
    required String actorUid,
  }) {
    final normalizedType = eventType.trim().toLowerCase();
    return '${normalizedType}_${matchId.trim()}_${entityId.trim()}_${actorUid.trim()}';
  }

  static String firestoreDocumentId(String idempotencyKey) {
    return idempotencyKey
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }
}

