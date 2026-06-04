/// A worker-visible job like from [swipe_actions].
class WorkerSwipeLikeEntry {
  const WorkerSwipeLikeEntry({
    required this.id,
    required this.actorUid,
    required this.targetUid,
    required this.jobId,
    required this.timestamp,
    required this.isOutgoing,
  });

  final String id;
  final String actorUid;
  final String targetUid;
  final String jobId;
  final DateTime? timestamp;

  /// True when the current worker swiped right on a job (worker is [actorUid]).
  final bool isOutgoing;

  String get employerUid => isOutgoing ? targetUid : actorUid;
}
