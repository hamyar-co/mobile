import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'app_storage.dart';
import 'web_storage.dart';

final secureStorageProvider = Provider<AppStorage>((ref) {
  if (kIsWeb) {
    return WebStorage();
  }
  return NativeSecureStorage();
});

class NativeSecureStorage implements AppStorage {
  final _storage = const FlutterSecureStorage();

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _activeRoleKey = 'active_role';
  static const _userIdKey = 'user_id';
  static const _userNameKey = 'user_name';

  @override
  Future<void> saveAccessToken(String token) async =>
      _storage.write(key: _accessTokenKey, value: token);

  @override
  Future<String?> getAccessToken() async =>
      _storage.read(key: _accessTokenKey);

  @override
  Future<void> saveRefreshToken(String token) async =>
      _storage.write(key: _refreshTokenKey, value: token);

  @override
  Future<String?> getRefreshToken() async =>
      _storage.read(key: _refreshTokenKey);

  @override
  Future<void> saveActiveRole(String role) async =>
      _storage.write(key: _activeRoleKey, value: role);

  @override
  Future<String?> getActiveRole() async =>
      _storage.read(key: _activeRoleKey);

  @override
  Future<void> saveUserId(String id) async =>
      _storage.write(key: _userIdKey, value: id);

  @override
  Future<String?> getUserId() async =>
      _storage.read(key: _userIdKey);

  @override
  Future<void> saveUserName(String name) async =>
      _storage.write(key: _userNameKey, value: name);

  @override
  Future<String?> getUserName() async =>
      _storage.read(key: _userNameKey);

  @override
  Future<void> clear() async {
    await _storage.deleteAll();
  }
}
