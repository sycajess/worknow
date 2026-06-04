import "schedule_proposal_status.dart";

class ScheduleProposal {
  const ScheduleProposal({
    required this.id,
    required this.conversationId,
    required this.matchId,
    required this.proposerUid,
    required this.proposedAt,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.scheduleType,
    this.jobId,
    this.note,
    this.lastResponderUid,
    this.lastRespondedAt,
  });

  final String id;
  final String conversationId;
  final String matchId;
  final String proposerUid;
  final DateTime proposedAt;
  final ScheduleProposalStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String scheduleType;
  final String? jobId;
  final String? note;
  final String? lastResponderUid;
  final DateTime? lastRespondedAt;
}
