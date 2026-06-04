import '../logging/app_logger.dart';

/// Rolling samples for tuning Firestore / discovery latency (not production APM).
final class QueryLatencyTracker {
  QueryLatencyTracker._();

  static final QueryLatencyTracker instance = QueryLatencyTracker._();

  static const int _maxSamples = 64;
  static const int _logEveryNSamples = 12;

  final List<int> _swipeMs = <int>[];
  final List<int> _chatFirstSnapshotMs = <int>[];
  int _swipeCount = 0;
  int _chatCount = 0;

  void recordSwipeFetchMs(int milliseconds) {
    _push(_swipeMs, milliseconds);
    _swipeCount++;
    if (_swipeCount % _logEveryNSamples == 0) {
      appLogger.i(
        '[perf] swipe_fetch_ms_p50=${_p50(_swipeMs)} '
        'swipe_fetch_ms_p95=${_p95(_swipeMs)} n=${_swipeMs.length}',
      );
    }
  }

  void recordChatFirstSnapshotMs(int milliseconds) {
    _push(_chatFirstSnapshotMs, milliseconds);
    _chatCount++;
    if (_chatCount % _logEveryNSamples == 0) {
      appLogger.i(
        '[perf] chat_messages_first_snapshot_ms_p50=${_p50(_chatFirstSnapshotMs)} '
        'chat_messages_first_snapshot_ms_p95=${_p95(_chatFirstSnapshotMs)} '
        'n=${_chatFirstSnapshotMs.length}',
      );
    }
  }

  void _push(List<int> bucket, int value) {
    if (bucket.length >= _maxSamples) {
      bucket.removeAt(0);
    }
    bucket.add(value);
  }

  int _p95(List<int> samples) {
    if (samples.isEmpty) {
      return 0;
    }
    final sorted = List<int>.from(samples)..sort();
    final idx = ((sorted.length * 0.95).ceil() - 1).clamp(0, sorted.length - 1);
    return sorted[idx];
  }

  int _p50(List<int> samples) {
    if (samples.isEmpty) {
      return 0;
    }
    final sorted = List<int>.from(samples)..sort();
    final idx = ((sorted.length * 0.50).ceil() - 1).clamp(0, sorted.length - 1);
    return sorted[idx];
  }
}

