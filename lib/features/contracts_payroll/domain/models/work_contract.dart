enum WorkContractStatus {
  pending,
  accepted,
  rejected,
  needsRevision;

  static WorkContractStatus fromValue(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'accepted':
        return WorkContractStatus.accepted;
      case 'rejected':
        return WorkContractStatus.rejected;
      case 'needs_revision':
        return WorkContractStatus.needsRevision;
      case 'pending':
      default:
        return WorkContractStatus.pending;
    }
  }

  String get value {
    switch (this) {
      case WorkContractStatus.pending:
        return 'pending';
      case WorkContractStatus.accepted:
        return 'accepted';
      case WorkContractStatus.rejected:
        return 'rejected';
      case WorkContractStatus.needsRevision:
        return 'needs_revision';
    }
  }
}

class WorkContract {
  const WorkContract({
    required this.id,
    required this.matchId,
    required this.jobId,
    required this.conversationId,
    required this.employerUid,
    required this.workerUid,
    required this.jobTitle,
    required this.companyName,
    required this.payRateLabel,
    required this.scheduleLabel,
    required this.jobLocation,
    required this.termsOfWork,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String matchId;
  final String jobId;
  final String conversationId;
  final String employerUid;
  final String workerUid;
  final String jobTitle;
  final String companyName;
  final String payRateLabel;
  final String scheduleLabel;
  final String jobLocation;
  final String termsOfWork;
  final WorkContractStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
}
