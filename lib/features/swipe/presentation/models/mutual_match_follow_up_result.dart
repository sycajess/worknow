/// Result after saving a like and running mutual-match evaluation.
class MutualMatchFollowUpResult {
  const MutualMatchFollowUpResult({
    required this.showCelebration,
    required this.matchId,
    required this.chatUnlocked,
  });

  /// True only when this like **created** the match (second liker).
  final bool showCelebration;
  final String? matchId;
  final bool chatUnlocked;

  static const none = MutualMatchFollowUpResult(
    showCelebration: false,
    matchId: null,
    chatUnlocked: false,
  );
}
