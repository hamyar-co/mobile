import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/config/demo_mode_controller.dart';
import '../../../core/network/dio_client.dart';
import '../domain/user_model.dart';
import 'auth_api.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.read(dioClientProvider);
  return AuthRepository(AuthApi(dio), ref);
});

class AuthRepository {
  final AuthApi _api;
  final Ref _ref;

  AuthRepository(this._api, this._ref);

  bool get _isDemo => _ref.read(demoModeProvider);

  Future<Map<String, dynamic>> sendOtp(String phone) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(seconds: 1));
      return const {};
    }
    return _api.sendOtp(phone);
  }

  String? extractDevOtp(Map<String, dynamic> response) =>
      _api.extractDevOtp(response);

  Future<AuthLoginResult> verifyOtp(
    String phone,
    String otp, {
    String? name,
  }) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(seconds: 1));
      return AuthLoginResult(
        accessToken:
            'demo_access_token_${DateTime.now().millisecondsSinceEpoch}',
        refreshToken:
            'demo_refresh_token_${DateTime.now().millisecondsSinceEpoch}',
        user: UserModel(
          id: AppConfig.mockUserId,
          phone: phone,
          name: name ?? AppConfig.mockUserName,
          roles: [UserRole.customer, UserRole.ambassador],
          activeRole: UserRole.customer,
          isAmbassadorApproved: false,
          rating: 4.8,
          totalJobs: 12,
        ),
      );
    }
    final response = await _api.verifyOtp(phone, otp, name);
    final data = response['data'] as Map<String, dynamic>;
    return AuthLoginResult(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String?,
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<AuthSwitchRoleResult> switchRole(UserRole role) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return AuthSwitchRoleResult(
        accessToken:
            'demo_access_token_${DateTime.now().millisecondsSinceEpoch}',
        user: UserModel(
          id: AppConfig.mockUserId,
          phone: AppConfig.mockPhone,
          name: AppConfig.mockUserName,
          roles: [UserRole.customer, UserRole.ambassador],
          activeRole: role,
          isAmbassadorApproved: true,
          rating: 4.8,
          totalJobs: 12,
        ),
      );
    }
    final response = await _api.switchRole(role.value);
    final data = response['data'] as Map<String, dynamic>;
    return AuthSwitchRoleResult(
      accessToken: data['accessToken'] as String,
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<AuthRefreshResult> refreshToken(String token) async {
    if (_isDemo) {
      return AuthRefreshResult(
        accessToken: 'demo_refreshed_token',
        refreshToken: 'demo_refresh_token',
      );
    }
    final response = await _api.refreshToken(token);
    final data = response['data'] as Map<String, dynamic>;
    return AuthRefreshResult(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String?,
    );
  }
}

class AuthLoginResult {
  final String accessToken;
  final String? refreshToken;
  final UserModel user;

  const AuthLoginResult({
    required this.accessToken,
    this.refreshToken,
    required this.user,
  });
}

class AuthSwitchRoleResult {
  final String accessToken;
  final UserModel user;

  const AuthSwitchRoleResult({
    required this.accessToken,
    required this.user,
  });
}

class AuthRefreshResult {
  final String accessToken;
  final String? refreshToken;

  const AuthRefreshResult({
    required this.accessToken,
    this.refreshToken,
  });
}
