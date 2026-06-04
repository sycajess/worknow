import "package:cloud_firestore/cloud_firestore.dart";

import "../../domain/models/schedule_appointment.dart";
import "../../domain/models/schedule_appointment_status.dart";

class ScheduleAppointmentMapper {
  const ScheduleAppointmentMapper._();

  static ScheduleAppointment fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    return ScheduleAppointment(
      id: id,
      conversationId: map["conversationId"] as String? ?? "",
      matchId: map["matchId"] as String? ?? "",
      proposalId: map["proposalId"] as String? ?? "",
      scheduledAt: _toDateTime(map["scheduledAt"]),
      status: ScheduleAppointmentStatus.fromValue(
        map["status"] as String? ?? ScheduleAppointmentStatus.confirmed.value,
      ),
      updatedBy: map["updatedBy"] as String? ?? "",
      updatedAt: _toDateTime(map["updatedAt"]),
      scheduleType: (map["scheduleType"] as String? ?? "interview").trim(),
      jobId: map["jobId"] as String?,
    );
  }

  static DateTime _toDateTime(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return DateTime.now();
  }
}
