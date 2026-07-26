import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/config/demo_mode_controller.dart';
import '../../../../core/services/token_refresh_service.dart';
import '../../../../core/socket/socket_service.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_state.dart';
import '../../domain/user_model.dart';

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    try {
      final storage = ref.read(secureStorageProvider);
      final tokenRefresh = ref.read(tokenRefreshServiceProvider);

      final isExpired = await tokenRefresh.isTokenExpired();
      if (isExpired) {
        await _refreshAccessToken();
      }

      final token = await storage.getAccessToken();
      if (token == null || token.isEmpty) {
        return const AuthStateUnauthenticated();
      }

      if (token.startsWith('demo_')) {
        final userId = await storage.getUserId() ?? AppConfig.mockUserId;
        final roleStr = await storage.getActiveRole() ?? 'customer';
        final activeRole = UserRole.fromString(roleStr);
        final demoUser = UserModel(
          id: userId,
          phone: AppConfig.mockPhone,
          name: AppConfig.mockUserName,
          roles: [UserRole.customer, UserRole.ambassador],
          activeRole: activeRole,
          isAmbassadorApproved: true,
          rating: 4.8,
          totalJobs: 12,
        );
        return AuthStateAuthenticated(
          userId: demoUser.id,
          roles: demoUser.roles.map((e) => e.value).toList(),
          activeRole: demoUser.activeRole,
          isAmbassadorApproved: demoUser.isAmbassadorApproved,
          user: demoUser,
        );
      }

      try {
        final payload = JwtDecoder.decode(token);
        if (payload.isEmpty) {
          await storage.clear();
          return const AuthStateUnauthenticated();
        }
        final savedName = await storage.getUserName();
        final user = UserModel(
          id: payload['sub'] as String? ?? '',
          phone: payload['phone'] as String? ?? '',
          name: payload['name'] as String? ?? savedName,
          roles: ((payload['roles'] as List<dynamic>?) ?? [])
              .map((e) => UserRole.fromString(e as String))
              .toList(),
          activeRole: payload['activeRole'] != null
              ? UserRole.fromString(payload['activeRole'] as String)
              : UserRole.customer,
          isAmbassadorApproved:
              payload['isAmbassadorApproved'] as bool? ?? false,
        );
        return AuthStateAuthenticated(
          userId: user.id,
          roles: user.roles.map((e) => e.value).toList(),
          activeRole: user.activeRole,
          isAmbassadorApproved: user.isAmbassadorApproved,
          user: user,
        );
      } catch (_) {
        await storage.clear();
        return const AuthStateUnauthenticated();
      }
    } catch (_) {
      return const AuthStateUnauthenticated();
    }
  }

  Future<Map<String, dynamic>> sendOtp(String phone) async {
    final repository = ref.read(authRepositoryProvider);
    return repository.sendOtp(phone).timeout(
      const Duration(seconds: 30),
      onTimeout: () => throw TimeoutException(
        'ارسال کد بیش از حد طول کشید. لطفاً اتصال اینترنت و وضعیت پیام‌رسان‌ها را بررسی کنید',
      ),
    );
  }

  Future<void> verifyOtp(
    String phone,
    String otp, {
    String? name,
  }) async {
    final repository = ref.read(authRepositoryProvider);
    final storage = ref.read(secureStorageProvider);
    final result = await repository.verifyOtp(phone, otp, name: name);

    await storage.saveAccessToken(result.accessToken);
    if (result.refreshToken != null) {
      await storage.saveRefreshToken(result.refreshToken!);
    }
    await storage.saveActiveRole(result.user.activeRole.value);
    await storage.saveUserId(result.user.id);
    if (result.user.name != null) {
      await storage.saveUserName(result.user.name!);
    }

    if (!ref.read(demoModeProvider) &&
        !result.accessToken.startsWith('demo_')) {
      try {
        ref.read(socketServiceProvider).connect(result.accessToken);
      } catch (_) {}
    }

    state = AsyncValue.data(
      AuthStateAuthenticated(
        userId: result.user.id,
        roles: result.user.roles.map((e) => e.value).toList(),
        activeRole: result.user.activeRole,
        isAmbassadorApproved: result.user.isAmbassadorApproved,
        user: result.user,
      ),
    );
  }

  Future<void> switchRole(UserRole role) async {
    final repository = ref.read(authRepositoryProvider);
    final storage = ref.read(secureStorageProvider);
    final result = await repository.switchRole(role);

    await storage.saveAccessToken(result.accessToken);
    await storage.saveActiveRole(role.value);
    if (result.user.name != null) {
      await storage.saveUserName(result.user.name!);
    }

    if (!ref.read(demoModeProvider) &&
        !result.accessToken.startsWith('demo_')) {
      try {
        ref.read(socketServiceProvider).reconnect(result.accessToken);
      } catch (_) {}
    }

    state = AsyncValue.data(
      AuthStateAuthenticated(
        userId: result.user.id,
        roles: result.user.roles.map((e) => e.value).toList(),
        activeRole: role,
        isAmbassadorApproved: result.user.isAmbassadorApproved,
        user: result.user,
      ),
    );
  }

  Future<void> _refreshAccessToken() async {
    try {
      final storage = ref.read(secureStorageProvider);
      final refreshToken = await storage.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        await logout();
        return;
      }

      if (refreshToken.startsWith('demo_')) {
        return;
      }
    } catch (_) {
      await logout();
    }
  }

  Future<void> logout() async {
    try {
      final storage = ref.read(secureStorageProvider);
      await storage.clear();
    } catch (_) {}
    try {
      ref.read(socketServiceProvider).disconnect();
    } catch (_) {}
    state = const AsyncValue.data(AuthStateUnauthenticated());
  }
}
