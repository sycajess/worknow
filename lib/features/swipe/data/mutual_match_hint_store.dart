import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'mutual_match_hint_local_storage.dart';

/// Persists whether the user has seen the mutual-match chat hint snackbar.
class MutualMatchHintStore {
  MutualMatchHintStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  final Set<String> _seenInMemory = <String>{};

  String _key(String uid) => 'worknow.mutual_match_hint.${uid.trim()}';

  Future<bool> hasSeen({required String uid}) async {
    final id = uid.trim();
    if (id.isEmpty) return true;
    if (_seenInMemory.contains(id)) return true;

    if (kIsWeb) {
      if (readMutualMatchHintLocal(id)) {
        _seenInMemory.add(id);
        return true;
      }
      return false;
    }

    try {
      final value = await _storage.read(key: _key(id));
      if (value == '1') {
        _seenInMemory.add(id);
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> markSeen({required String uid}) async {
    final id = uid.trim();
    if (id.isEmpty) return;
    _seenInMemory.add(id);

    if (kIsWeb) {
      writeMutualMatchHintLocal(id);
      return;
    }

    try {
      await _storage.write(key: _key(id), value: '1');
    } catch (_) {}
  }

  /// Removes persisted hint state for [uid] (e.g. on sign-out).
  Future<void> clearForUser(String uid) async {
    final id = uid.trim();
    if (id.isEmpty) return;
    _seenInMemory.remove(id);

    if (kIsWeb) {
      clearMutualMatchHintLocal(id);
      return;
    }

    try {
      await _storage.delete(key: _key(id));
    } catch (_) {}
  }
}
