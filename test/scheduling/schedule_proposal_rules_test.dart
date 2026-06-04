import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/scheduling/domain/schedule_proposal_rules.dart';
import 'package:worknow/features/scheduling/domain/models/schedule_proposal_status.dart';
import 'package:worknow/features/scheduling/domain/models/schedule_response_action.dart';

void main() {
  group('ScheduleProposalRules', () {
    test('canRespondToProposal only for pending or countered', () {
      expect(
        ScheduleProposalRules.canRespondToProposal(
          ScheduleProposalStatus.pending,
        ),
        isTrue,
      );
      expect(
        ScheduleProposalRules.canRespondToProposal(
          ScheduleProposalStatus.countered,
        ),
        isTrue,
      );
      expect(
        ScheduleProposalRules.canRespondToProposal(
          ScheduleProposalStatus.accepted,
        ),
        isFalse,
      );
    });

    test('statusAfterAction maps accept/decline/counter', () {
      expect(
        ScheduleProposalRules.statusAfterAction(ScheduleResponseAction.accept),
        ScheduleProposalStatus.accepted,
      );
      expect(
        ScheduleProposalRules.statusAfterAction(ScheduleResponseAction.decline),
        ScheduleProposalStatus.declined,
      );
      expect(
        ScheduleProposalRules.statusAfterAction(ScheduleResponseAction.counter),
        ScheduleProposalStatus.countered,
      );
    });

    test('assertCounterHasProposedAt throws when null', () {
      expect(
        () => ScheduleProposalRules.assertCounterHasProposedAt(null),
        throwsArgumentError,
      );
    });
  });
}
