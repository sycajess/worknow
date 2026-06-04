/// Deterministic `swipe_actions` document ids — shared by client writes and diagnostics.
///
/// Must stay stable across retries/offline queue replays (do not embed queue labels).
final class SwipeActionDocumentId {
  SwipeActionDocumentId._();

  static String forJobDecision({
    required String actorUid,
    required String targetUid,
    required String action,
    required String jobId,
  }) {
    return [
      _normalize(actorUid),
      _normalize(targetUid),
      _normalize(action),
      _normalize(jobId),
    ].join('__');
  }

  static String forPassWithoutJob({
    required String actorUid,
    required String targetUid,
  }) {
    return [
      _normalize(actorUid),
      _normalize(targetUid),
      _normalize('pass'),
      _normalize('none'),
    ].join('__');
  }

  static String _normalize(String value) {
    final normalized = value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return normalized.isEmpty ? 'unknown' : normalized;
  }
}
