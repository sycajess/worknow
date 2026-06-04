/// Tracks which mutual matches already showed the celebration overlay this session.
final class MutualMatchCelebrationSession {
  MutualMatchCelebrationSession._();

  static final MutualMatchCelebrationSession instance =
      MutualMatchCelebrationSession._();

  final Set<String> _shownMatchIds = <String>{};

  bool hasShown(String matchId) {
    final id = matchId.trim();
    return id.isEmpty || _shownMatchIds.contains(id);
  }

  /// Returns false if this match was already marked shown.
  bool tryMarkShown(String matchId) {
    final id = matchId.trim();
    if (id.isEmpty) return false;
    if (_shownMatchIds.contains(id)) return false;
    _shownMatchIds.add(id);
    return true;
  }

  void clear() => _shownMatchIds.clear();
}
