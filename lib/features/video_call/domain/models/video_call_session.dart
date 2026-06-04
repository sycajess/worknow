enum VideoCallSessionStatus {
  ringing,
  active,
  declined,
  ended,
  missed;

  static VideoCallSessionStatus fromValue(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'ringing':
        return VideoCallSessionStatus.ringing;
      case 'active':
        return VideoCallSessionStatus.active;
      case 'declined':
        return VideoCallSessionStatus.declined;
      case 'missed':
        return VideoCallSessionStatus.missed;
      case 'ended':
      default:
        return VideoCallSessionStatus.ended;
    }
  }
}

class VideoCallSession {
  const VideoCallSession({
    required this.id,
    required this.conversationId,
    required this.matchId,
    required this.callerUid,
    required this.calleeUid,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.jobId,
    this.jobTitle,
    this.endedAt,
    this.endedBy,
  });

  final String id;
  final String conversationId;
  final String matchId;
  final String callerUid;
  final String calleeUid;
  final VideoCallSessionStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? jobId;
  final String? jobTitle;
  final DateTime? endedAt;
  final String? endedBy;

  bool involvesUser(String uid) =>
      callerUid.trim() == uid.trim() || calleeUid.trim() == uid.trim();

  bool get isTerminal =>
      status == VideoCallSessionStatus.declined ||
      status == VideoCallSessionStatus.ended ||
      status == VideoCallSessionStatus.missed;

  VideoCallSession copyWith({
    VideoCallSessionStatus? status,
    DateTime? updatedAt,
    DateTime? endedAt,
    String? endedBy,
  }) {
    return VideoCallSession(
      id: id,
      conversationId: conversationId,
      matchId: matchId,
      callerUid: callerUid,
      calleeUid: calleeUid,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      jobId: jobId,
      jobTitle: jobTitle,
      endedAt: endedAt ?? this.endedAt,
      endedBy: endedBy ?? this.endedBy,
    );
  }
}
