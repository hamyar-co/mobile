import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_storage.dart';

final webStorageProvider = Provider<AppStorage>((ref) {
  return WebStorage();
});

class WebStorage implements AppStorage {
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _activeRoleKey = 'active_role';
  static const _userIdKey = 'user_id';
  static const _userNameKey = 'user_name';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<void> saveAccessToken(String token) async {
    final prefs = await _prefs;
    await prefs.setString(_accessTokenKey, token);
  }

  @override
  Future<String?> getAccessToken() async {
    final prefs = await _prefs;
    return prefs.getString(_accessTokenKey);
  }

  @override
  Future<void> saveRefreshToken(String token) async {
    final prefs = await _prefs;
    await prefs.setString(_refreshTokenKey, token);
  }

  @override
  Future<String?> getRefreshToken() async {
    final prefs = await _prefs;
    return prefs.getString(_refreshTokenKey);
  }

  @override
  Future<void> saveActiveRole(String role) async {
    final prefs = await _prefs;
    await prefs.setString(_activeRoleKey, role);
  }

  @override
  Future<String?> getActiveRole() async {
    final prefs = await _prefs;
    return prefs.getString(_activeRoleKey);
  }

  @override
  Future<void> saveUserId(String id) async {
    final prefs = await _prefs;
    await prefs.setString(_userIdKey, id);
  }

  @override
  Future<String?> getUserId() async {
    final prefs = await _prefs;
    return prefs.getString(_userIdKey);
  }

  @override
  Future<void> saveUserName(String name) async {
    final prefs = await _prefs;
    await prefs.setString(_userNameKey, name);
  }

  @override
  Future<String?> getUserName() async {
    final prefs = await _prefs;
    return prefs.getString(_userNameKey);
  }

  @override
  Future<void> clear() async {
    final prefs = await _prefs;
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_activeRoleKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userNameKey);
  }
}
