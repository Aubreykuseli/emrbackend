import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mustteach_emr/config/app_config.dart';

class SecureStorage {
  final FlutterSecureStorage _storage;

  SecureStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  /// Save access token
  Future<void> saveAccessToken(String token) async {
    await _storage.write(
      key: AppConfig.storageKeyAccessToken,
      value: token,
    );
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    return await _storage.read(
      key: AppConfig.storageKeyAccessToken,
    );
  }

  /// Delete access token
  Future<void> deleteAccessToken() async {
    await _storage.delete(
      key: AppConfig.storageKeyAccessToken,
    );
  }

  /// Save refresh token
  Future<void> saveRefreshToken(String token) async {
    await _storage.write(
      key: AppConfig.storageKeyRefreshToken,
      value: token,
    );
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return await _storage.read(
      key: AppConfig.storageKeyRefreshToken,
    );
  }

  /// Delete refresh token
  Future<void> deleteRefreshToken() async {
    await _storage.delete(
      key: AppConfig.storageKeyRefreshToken,
    );
  }

  /// Save MFA secret
  Future<void> saveMFASecret(String secret) async {
    await _storage.write(
      key: AppConfig.storageKeyMFASecret,
      value: secret,
    );
  }

  /// Get MFA secret
  Future<String?> getMFASecret() async {
    return await _storage.read(
      key: AppConfig.storageKeyMFASecret,
    );
  }

  /// Delete MFA secret
  Future<void> deleteMFASecret() async {
    await _storage.delete(
      key: AppConfig.storageKeyMFASecret,
    );
  }

  /// Save user data as JSON string
  Future<void> saveUserData(String userJsonString) async {
    await _storage.write(
      key: AppConfig.storageKeyUser,
      value: userJsonString,
    );
  }

  /// Get user data
  Future<String?> getUserData() async {
    return await _storage.read(
      key: AppConfig.storageKeyUser,
    );
  }

  /// Delete user data
  Future<void> deleteUserData() async {
    await _storage.delete(
      key: AppConfig.storageKeyUser,
    );
  }

  /// Clear all secure storage (on logout)
  Future<void> clear() async {
    await _storage.deleteAll();
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
