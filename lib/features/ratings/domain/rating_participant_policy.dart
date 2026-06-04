/// Validates rater/ratee membership for a match (mirrors [RatingRepository]).
abstract final class RatingParticipantPolicy {
  static bool bothAreMatchParticipants(
    Set<String> participantUids,
    String raterUid,
    String rateeUid,
  ) {
    final r = raterUid.trim();
    final e = rateeUid.trim();
    return participantUids.contains(r) && participantUids.contains(e);
  }
}

