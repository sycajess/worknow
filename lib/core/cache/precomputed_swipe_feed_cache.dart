import '../../features/swipe/presentation/models/swipe_profile_card_item.dart';

/// In-memory last live discovery deck (instant reopen; not `swipe_feed`).
final class PrecomputedSwipeFeedCache {
  PrecomputedSwipeFeedCache._();

  static final PrecomputedSwipeFeedCache instance = PrecomputedSwipeFeedCache._();

  static const Duration ttl = Duration(minutes: 15);

  final Map<String, _Entry> _entries = <String, _Entry>{};

  String keyFor(String userId, String modeName) => '${userId.trim()}|$modeName';

  List<SwipeProfileCardItem>? get(String cacheKey) {
    final entry = _entries[cacheKey];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.insertedAt) > ttl) {
      _entries.remove(cacheKey);
      return null;
    }
    return List<SwipeProfileCardItem>.from(entry.items);
  }

  void put(String cacheKey, List<SwipeProfileCardItem> items) {
    if (cacheKey.trim().isEmpty) return;
    _entries[cacheKey] = _Entry(
      items: List<SwipeProfileCardItem>.from(items),
      insertedAt: DateTime.now(),
    );
  }

  void clearForUser(String userId) {
    final prefix = '${userId.trim()}|';
    _entries.removeWhere((key, _) => key.startsWith(prefix));
  }

  void clearAll() => _entries.clear();
}

class _Entry {
  _Entry({required this.items, required this.insertedAt});

  final List<SwipeProfileCardItem> items;
  final DateTime insertedAt;
}
