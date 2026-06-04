import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureTokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _sessionTokenKey = 'worknow.session_token';
  static const String _refreshTokenKey = 'worknow.refresh_token';

  final FlutterSecureStorage _storage;

  Future<void> saveSessionToken(String token) async {
    await _storage.write(key: _sessionTokenKey, value: token.trim());
  }

  Future<String?> readSessionToken() {
    return _storage.read(key: _sessionTokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _refreshTokenKey, value: token.trim());
  }

  Future<String?> readRefreshToken() {
    return _storage.read(key: _refreshTokenKey);
  }

  Future<void> clearAllTokens() async {
    await _storage.delete(key: _sessionTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }
}
