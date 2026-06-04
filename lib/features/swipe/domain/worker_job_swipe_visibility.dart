import 'package:cloud_firestore/cloud_firestore.dart';

/// Tracks worker swipe history for a single job posting.
class WorkerJobSwipeState {
  WorkerJobSwipeState({
    this.liked = false,
    this.passCount = 0,
    this.lastPassAt,
  });

  bool liked;
  int passCount;
  DateTime? lastPassAt;

  /// Tinder-style: any pass or like removes the job from the swipe deck permanently.
  bool isHiddenFromFeed(DateTime now) {
    if (liked) return true;
    if (passCount > 0) return true;
    return false;
  }

  bool canSwipe(DateTime now) => !isHiddenFromFeed(now);
}

/// Aggregated worker swipe history keyed by job id.
class WorkerJobSwipeHistory {
  WorkerJobSwipeHistory(this._byJobId);

  factory WorkerJobSwipeHistory.fromSwipeDocs(
    Iterable<Map<String, dynamic>> docs,
  ) {
    final byJobId = <String, WorkerJobSwipeState>{};

    for (final data in docs) {
      final jobId = (data['jobId'] as String? ?? '').trim();
      if (jobId.isEmpty) continue;

      final action = (data['action'] as String? ?? '').trim().toLowerCase();
      final timestamp = _parseTimestamp(data['timestamp']);
      final state = byJobId.putIfAbsent(jobId, WorkerJobSwipeState.new);

      if (action == 'like') {
        state.liked = true;
      } else if (action == 'pass') {
        state.passCount++;
        if (timestamp != null &&
            (state.lastPassAt == null || timestamp.isAfter(state.lastPassAt!))) {
          state.lastPassAt = timestamp;
        }
      }
    }

    return WorkerJobSwipeHistory(byJobId);
  }

  final Map<String, WorkerJobSwipeState> _byJobId;

  bool shouldHideJob(String jobId, DateTime now) {
    final state = _byJobId[jobId];
    if (state == null) return false;
    return state.isHiddenFromFeed(now);
  }

  bool canSwipeJob(String jobId, DateTime now) {
    final state = _byJobId[jobId];
    if (state == null) return true;
    return state.canSwipe(now);
  }
}

DateTime? _parseTimestamp(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}
