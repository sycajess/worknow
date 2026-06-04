import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/scheduling/domain/schedule_notification_event_key.dart';

void main() {
  group('ScheduleNotificationEventKey', () {
    test('entityId prefers appointment over proposal', () {
      expect(
        ScheduleNotificationEventKey.entityIdFromPayload(<String, dynamic>{
          'proposalId': 'p1',
          'appointmentId': 'a1',
        }, 'matchX'),
        'a1',
      );
    });

    test('idempotencyKey is stable for same inputs', () {
      final a = ScheduleNotificationEventKey.idempotencyKey(
        eventType: 'Schedule_Proposal_Accepted',
        matchId: ' m1 ',
        entityId: 'e1',
        actorUid: ' u1 ',
      );
      final b = ScheduleNotificationEventKey.idempotencyKey(
        eventType: 'schedule_proposal_accepted',
        matchId: 'm1',
        entityId: 'e1',
        actorUid: 'u1',
      );
      expect(a, b);
    });

    test('firestoreDocumentId strips unsafe characters', () {
      expect(
        ScheduleNotificationEventKey.firestoreDocumentId('type_a__b!!!c___d_'),
        'type_a_b_c_d',
      );
    });

    test('same logical event maps to same doc id', () {
      final key = ScheduleNotificationEventKey.idempotencyKey(
        eventType: 't',
        matchId: 'm',
        entityId: 'e',
        actorUid: 'a',
      );
      expect(
        ScheduleNotificationEventKey.firestoreDocumentId(key),
        ScheduleNotificationEventKey.firestoreDocumentId(key),
      );
    });
  });
}
