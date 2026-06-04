/// An employer-visible worker like from [swipe_actions].
class EmployerIncomingWorkerLikeEntry {
  const EmployerIncomingWorkerLikeEntry({
    required this.id,
    required this.workerUid,
    required this.employerUid,
    required this.jobId,
    required this.timestamp,
  });

  final String id;
  final String workerUid;
  final String employerUid;
  final String jobId;
  final DateTime? timestamp;
}
