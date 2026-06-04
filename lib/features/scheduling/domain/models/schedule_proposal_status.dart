enum ScheduleProposalStatus {
  pending,
  accepted,
  declined,
  countered;

  static ScheduleProposalStatus fromValue(String value) {
    switch (value) {
      case "pending":
        return ScheduleProposalStatus.pending;
      case "accepted":
        return ScheduleProposalStatus.accepted;
      case "declined":
        return ScheduleProposalStatus.declined;
      case "countered":
        return ScheduleProposalStatus.countered;
      default:
        throw ArgumentError("Unsupported schedule proposal status: $value");
    }
  }

  String get value => name;
}

