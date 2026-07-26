abstract class AppStorage {
  Future<void> saveAccessToken(String token);
  Future<String?> getAccessToken();
  Future<void> saveRefreshToken(String token);
  Future<String?> getRefreshToken();
  Future<void> saveActiveRole(String role);
  Future<String?> getActiveRole();
  Future<void> saveUserId(String id);
  Future<String?> getUserId();
  Future<void> saveUserName(String name);
  Future<String?> getUserName();
  Future<void> clear();
}
