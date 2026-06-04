import "schedule_appointment_status.dart";

class ScheduleAppointment {
  const ScheduleAppointment({
    required this.id,
    required this.conversationId,
    required this.matchId,
    required this.proposalId,
    required this.scheduledAt,
    required this.status,
    required this.updatedBy,
    required this.updatedAt,
    required this.scheduleType,
    this.jobId,
  });

  final String id;
  final String conversationId;
  final String matchId;
  final String proposalId;
  final DateTime scheduledAt;
  final ScheduleAppointmentStatus status;
  final String updatedBy;
  final DateTime updatedAt;
  final String scheduleType;
  final String? jobId;
}
