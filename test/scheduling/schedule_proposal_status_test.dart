import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/scheduling/domain/models/schedule_proposal_status.dart';

void main() {
  group('ScheduleProposalStatus.fromValue', () {
    test('parses known values', () {
      expect(
        ScheduleProposalStatus.fromValue('pending'),
        ScheduleProposalStatus.pending,
      );
      expect(
        ScheduleProposalStatus.fromValue('countered'),
        ScheduleProposalStatus.countered,
      );
    });

    test('throws on unknown', () {
      expect(
        () => ScheduleProposalStatus.fromValue('void'),
        throwsArgumentError,
      );
    });

    test('value roundtrips', () {
      for (final s in ScheduleProposalStatus.values) {
        expect(ScheduleProposalStatus.fromValue(s.value), s);
      }
    });
  });
}
