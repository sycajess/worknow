/// Deterministic match / conversation ids — must stay aligned with
/// `functions/src/index.ts` and `seed/create-match.js`.
class MatchIdUtils {
  MatchIdUtils._();

  static String computePairJobKey(String uidA, String uidB, String jobId) {
    final ordered = [uidA.trim(), uidB.trim()]
      ..sort((left, right) => left.compareTo(right));
    return [...ordered, jobId.trim()]
        .map(_stableKeyPart)
        .join('__');
  }

  static String computeMatchId(String pairJobKey) {
    return ['match', pairJobKey]
        .map((part) => _normalized(part).replaceAll(RegExp(r'[^a-z0-9]+'), '_'))
        .join('__');
  }

  static String conversationDocumentIdFromMatchId(String matchId) {
    final normalized = matchId
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return 'conversation_$normalized';
  }

  static String _normalized(String value) => value.trim().toLowerCase();

  static String _stableKeyPart(String value) {
    return _normalized(value).replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  }
}
