import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  final FlutterSecureStorage _storage;

  SecureStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
                resetOnError: true,
              ),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  static const String _keyToken = 'jwt_auth_token';
  static const String _keyRefreshToken = 'jwt_refresh_token';
  static const String _keyFinHash = 'fayda_fin_hash';
  static const String _keyUserData = 'cached_user_profile';
  static const String _keyLastSessionAt = 'last_session_timestamp';

  /// Save access token
  Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
    await _storage.write(
      key: _keyLastSessionAt,
      value: DateTime.now().toIso8601String(),
    );
  }

  /// Retrieve access token
  Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  /// Save refresh token
  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _keyRefreshToken, value: token);
  }

  /// Retrieve refresh token
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _keyRefreshToken);
  }

  /// Save Fayda FIN Hash (never store raw 12-digit FIN)
  Future<void> saveFinHash(String finHash) async {
    await _storage.write(key: _keyFinHash, value: finHash);
  }

  /// Retrieve saved FIN Hash
  Future<String?> getFinHash() async {
    return await _storage.read(key: _keyFinHash);
  }

  /// Save cached user data as JSON
  Future<void> saveUserData(Map<String, dynamic> userMap) async {
    final encoded = jsonEncode(userMap);
    await _storage.write(key: _keyUserData, value: encoded);
  }

  /// Retrieve cached user data
  Future<Map<String, dynamic>?> getUserData() async {
    final raw = await _storage.read(key: _keyUserData);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Check if user has an active session
  Future<bool> hasValidToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Clear all stored tokens and sessions
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
