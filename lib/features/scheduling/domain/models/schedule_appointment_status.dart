enum ScheduleAppointmentStatus {
  confirmed,
  completed,
  rescheduled,
  canceled;

  static ScheduleAppointmentStatus fromValue(String value) {
    switch (value) {
      case "confirmed":
        return ScheduleAppointmentStatus.confirmed;
      case "rescheduled":
        return ScheduleAppointmentStatus.rescheduled;
      case "completed":
        return ScheduleAppointmentStatus.completed;
      case "canceled":
        return ScheduleAppointmentStatus.canceled;
      default:
        throw ArgumentError("Unsupported appointment status: $value");
    }
  }

  String get value => name;
}

