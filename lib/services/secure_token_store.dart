import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// OAuth tokens never go into SharedPreferences, which is plain XML or JSON
/// and is included in backups. The platform keystore holds them instead
/// (Android Keystore, Windows credential storage, Apple keychain).
class SecureTokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      // Keystore unavailable (tests or unsupported platform).
      return null;
    }
  }

  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      // Keystore unavailable.
    }
  }

  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {
      // Keystore unavailable.
    }
  }
}
