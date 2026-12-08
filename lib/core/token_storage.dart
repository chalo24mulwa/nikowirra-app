import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wraps secure, encrypted storage (Android Keystore / Windows DPAPI via
/// flutter_secure_storage) for the bearer token pair. Never hold these in
/// plain SharedPreferences or in memory longer than needed.
class TokenStorage {
  TokenStorage._();
  static final instance = TokenStorage._();

  final _storage = const FlutterSecureStorage();

  static const _accessTokenKey = 'niko_access_token';
  static const _refreshTokenKey = 'niko_refresh_token';

  Future<void> save({required String accessToken, required String refreshToken}) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);
  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }
}
