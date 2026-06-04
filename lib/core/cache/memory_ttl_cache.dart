/// Simple in-memory TTL cache keyed by trimmed non-empty strings.
class MemoryTtlCache<T> {
  MemoryTtlCache({this.ttl = const Duration(minutes: 15)});

  final Duration ttl;
  final Map<String, _Entry<T>> _entries = <String, _Entry<T>>{};

  T? get(String key) {
    final normalized = key.trim();
    if (normalized.isEmpty) return null;
    final entry = _entries[normalized];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.insertedAt) > ttl) {
      _entries.remove(normalized);
      return null;
    }
    return entry.value;
  }

  void put(String key, T value) {
    final normalized = key.trim();
    if (normalized.isEmpty) return;
    _entries[normalized] = _Entry(value: value, insertedAt: DateTime.now());
  }

  void remove(String key) {
    _entries.remove(key.trim());
  }
}

class _Entry<T> {
  _Entry({required this.value, required this.insertedAt});

  final T value;
  final DateTime insertedAt;
}
