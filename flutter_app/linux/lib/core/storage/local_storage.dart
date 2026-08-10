import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  final SharedPreferences _preferences;

  LocalStorage(this._preferences);

  // User Preferences
  Future<void> setRememberMe(bool value) async {
    await _preferences.setBool('remember_me', value);
  }

  bool? getRememberMe() {
    return _preferences.getBool('remember_me');
  }

  Future<void> setLastEmail(String email) async {
    await _preferences.setString('last_email', email);
  }

  String? getLastEmail() {
    return _preferences.getString('last_email');
  }

  // App Settings
  Future<void> setThemeMode(String mode) async {
    await _preferences.setString('theme_mode', mode);
  }

  String? getThemeMode() {
    return _preferences.getString('theme_mode');
  }

  Future<void> setLanguage(String language) async {
    await _preferences.setString('language', language);
  }

  String? getLanguage() {
    return _preferences.getString('language');
  }

  // Biometric Settings
  Future<void> setBiometricEnabled(bool value) async {
    await _preferences.setBool('biometric_enabled', value);
  }

  bool? getBiometricEnabled() {
    return _preferences.getBool('biometric_enabled');
  }

  // Notification Settings
  Future<void> setNotificationsEnabled(bool value) async {
    await _preferences.setBool('notifications_enabled', value);
  }

  bool? getNotificationsEnabled() {
    return _preferences.getBool('notifications_enabled');
  }

  // Session Data
  Future<void> setLastSyncTime(DateTime dateTime) async {
    await _preferences.setString('last_sync_time', dateTime.toIso8601String());
  }

  DateTime? getLastSyncTime() {
    final lastSync = _preferences.getString('last_sync_time');
    return lastSync != null ? DateTime.tryParse(lastSync) : null;
  }

  // General string storage
  Future<void> setString(String key, String value) async {
    await _preferences.setString(key, value);
  }

  String? getString(String key) {
    return _preferences.getString(key);
  }

  // General int storage
  Future<void> setInt(String key, int value) async {
    await _preferences.setInt(key, value);
  }

  int? getInt(String key) {
    return _preferences.getInt(key);
  }

  // General bool storage
  Future<void> setBool(String key, bool value) async {
    await _preferences.setBool(key, value);
  }

  bool? getBool(String key) {
    return _preferences.getBool(key);
  }

  // General double storage
  Future<void> setDouble(String key, double value) async {
    await _preferences.setDouble(key, value);
  }

  double? getDouble(String key) {
    return _preferences.getDouble(key);
  }

  // Remove specific key
  Future<void> remove(String key) async {
    await _preferences.remove(key);
  }

  // Clear all user preferences (keep app settings)
  Future<void> clearUserData() async {
    await _preferences.remove('remember_me');
    await _preferences.remove('last_email');
    await _preferences.remove('last_sync_time');
  }

  // Clear all data
  Future<void> clear() async {
    await _preferences.clear();
  }
}
