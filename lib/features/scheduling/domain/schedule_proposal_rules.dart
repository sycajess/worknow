import 'models/schedule_proposal_status.dart';
import 'models/schedule_response_action.dart';

/// Pure scheduling transition rules mirrored by [FirebaseScheduleProposalRepository].
abstract final class ScheduleProposalRules {
  static bool canRespondToProposal(ScheduleProposalStatus status) {
    return status == ScheduleProposalStatus.pending ||
        status == ScheduleProposalStatus.countered;
  }

  static ScheduleProposalStatus statusAfterAction(
    ScheduleResponseAction action,
  ) {
    return switch (action) {
      ScheduleResponseAction.accept => ScheduleProposalStatus.accepted,
      ScheduleResponseAction.decline => ScheduleProposalStatus.declined,
      ScheduleResponseAction.counter => ScheduleProposalStatus.countered,
    };
  }

  static void assertCounterHasProposedAt(DateTime? counterProposedAt) {
    if (counterProposedAt == null) {
      throw ArgumentError('counterProposedAt is required for counter action.');
    }
  }
}

