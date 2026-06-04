import "package:cloud_firestore/cloud_firestore.dart";

import "../../domain/models/schedule_proposal.dart";
import "../../domain/models/schedule_proposal_status.dart";

class ScheduleProposalMapper {
  const ScheduleProposalMapper._();

  static ScheduleProposal fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    return ScheduleProposal(
      id: id,
      conversationId: map["conversationId"] as String? ?? "",
      matchId: map["matchId"] as String? ?? "",
      proposerUid: map["proposerUid"] as String? ?? "",
      proposedAt: _toDateTime(map["proposedAt"]),
      status: ScheduleProposalStatus.fromValue(
        map["status"] as String? ?? ScheduleProposalStatus.pending.value,
      ),
      createdAt: _toDateTime(map["createdAt"]),
      updatedAt: _toDateTime(map["updatedAt"]),
      scheduleType: (map["scheduleType"] as String? ?? "interview").trim(),
      jobId: map["jobId"] as String?,
      note: map["note"] as String?,
      lastResponderUid: map["lastResponderUid"] as String?,
      lastRespondedAt: _toNullableDateTime(map["lastRespondedAt"]),
    );
  }

  static DateTime _toDateTime(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return DateTime.now();
  }

  static DateTime? _toNullableDateTime(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return null;
  }
}
