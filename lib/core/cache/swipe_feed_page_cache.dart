import '../../features/swipe/presentation/models/swipe_discovery_filters.dart';
import '../../features/swipe/presentation/models/swipe_feed_page.dart';

/// Short-lived in-memory cache for discovery pages (session / TTL).
/// Firestore persistence covers offline reads; this reduces repeated mock/network work.
final class SwipeFeedPageCache {
  SwipeFeedPageCache._();

  static final SwipeFeedPageCache instance = SwipeFeedPageCache._();

  static const Duration ttl = Duration(minutes: 15);
  static const int maxEntries = 40;

  final Map<String, _Entry> _entries = <String, _Entry>{};

  /// [discoveryMode] must match [SwipeDiscoveryMode.name] so worker vs employer
  /// feeds never share the same cached page.
  SwipeFeedPage? get(
    String discoveryMode,
    SwipeDiscoveryFilters filters,
    int cursor,
    int pageSize,
  ) {
    final entry = _entry(discoveryMode, filters, cursor, pageSize);
    if (entry == null) return null;
    return entry.page;
  }

  /// Age of a cached page, or null if missing / expired.
  Duration? age(
    String discoveryMode,
    SwipeDiscoveryFilters filters,
    int cursor,
    int pageSize,
  ) {
    final entry = _entry(discoveryMode, filters, cursor, pageSize);
    if (entry == null) return null;
    return DateTime.now().difference(entry.insertedAt);
  }

  _Entry? _entry(
    String discoveryMode,
    SwipeDiscoveryFilters filters,
    int cursor,
    int pageSize,
  ) {
    final key = _key(discoveryMode, filters, cursor, pageSize);
    final entry = _entries[key];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.insertedAt) > ttl) {
      _entries.remove(key);
      return null;
    }
    return entry;
  }

  void put(
    String discoveryMode,
    SwipeDiscoveryFilters filters,
    int cursor,
    int pageSize,
    SwipeFeedPage page,
  ) {
    while (_entries.length >= maxEntries) {
      final oldestKey = _entries.keys.first;
      _entries.remove(oldestKey);
    }
    _entries[_key(discoveryMode, filters, cursor, pageSize)] = _Entry(
      page: page,
      insertedAt: DateTime.now(),
    );
  }

  void clear() => _entries.clear();

  String _key(
    String discoveryMode,
    SwipeDiscoveryFilters filters,
    int cursor,
    int pageSize,
  ) {
    final skills = filters.skills.toList()..sort();
    final windows = filters.availabilityWindows.toList()..sort();
    return '$discoveryMode|${filters.maxDistanceKm}|${filters.minPay}|${filters.maxPay}|'
        '${filters.roleCategory ?? ''}|${filters.sectorCategory ?? ''}|'
        '${skills.join(',')}|${windows.join(',')}|${filters.visaStatus ?? ''}|'
        '$cursor|$pageSize';
  }
}

class _Entry {
  _Entry({required this.page, required this.insertedAt});

  final SwipeFeedPage page;
  final DateTime insertedAt;
}

