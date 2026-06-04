import "../models/schedule_proposal.dart";
import "../models/schedule_appointment.dart";
import "../models/schedule_response_action.dart";

abstract class ScheduleProposalRepository {
  Stream<List<ScheduleProposal>> watchByConversation(String conversationId);
  Stream<List<ScheduleAppointment>> watchAppointmentsByConversation(
    String conversationId,
  );

  Future<void> createProposal({
    required String conversationId,
    required String matchId,
    required String proposerUid,
    required DateTime proposedAt,
    required String scheduleType,
    required String? jobId,
    String? note,
  });

  Future<void> respondToProposal({
    required String proposalId,
    required String responderUid,
    required ScheduleResponseAction action,
    DateTime? counterProposedAt,
    String? note,
  });

  Future<void> rescheduleAppointment({
    required String appointmentId,
    required String updaterUid,
    required DateTime newScheduledAt,
    String? note,
  });

  Future<void> cancelAppointment({
    required String appointmentId,
    required String updaterUid,
    String? note,
  });
}
