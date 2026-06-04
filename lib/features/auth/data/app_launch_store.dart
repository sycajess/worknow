import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Tracks whether the app has been opened on this device before.
class AppLaunchStore {
  AppLaunchStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _hasOpenedBeforeKey = 'worknow.app.has_opened_before';

  final FlutterSecureStorage _storage;

  Future<bool> hasOpenedBefore() async {
    final value = await _storage.read(key: _hasOpenedBeforeKey);
    return value == '1';
  }

  Future<void> markOpened() {
    return _storage.write(key: _hasOpenedBeforeKey, value: '1');
  }
}
