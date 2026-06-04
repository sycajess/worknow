/// Client-side ready-now window (must stay aligned with [FirebaseWorkerProfileRepository]).
abstract final class ReadyNowPolicy {
  static const Duration defaultWindow = Duration(hours: 48);

  static DateTime calculatedExpiry({
    required DateTime activatedAt,
    Duration window = defaultWindow,
  }) => activatedAt.add(window);

  /// `true` when the activation window has ended and ready-now should be cleared.
  static bool isExpired({
    required DateTime now,
    required DateTime activatedAt,
    Duration window = defaultWindow,
  }) => now.isAfter(activatedAt.add(window));
}

