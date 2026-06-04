import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/auth/data/app_launch_store.dart';

class _MemorySecureStorage extends FlutterSecureStorage {
  _MemorySecureStorage(this._values);

  final Map<String, String> _values;

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _values.remove(key);
      return;
    }
    _values[key] = value;
  }
}

void main() {
  group('AppLaunchStore', () {
    test('first launch is not returning, then subsequent launches are', () async {
      final storage = _MemorySecureStorage({});
      final store = AppLaunchStore(storage: storage);

      expect(await store.hasOpenedBefore(), isFalse);

      await store.markOpened();

      expect(await store.hasOpenedBefore(), isTrue);
    });
  });
}
