import 'package:dio/dio.dart';
import '../../../core/config/app_config.dart';

// Paths are RELATIVE — Dio's baseUrl (AppConfig.baseUrl) is prepended automatically.
// Never prefix with AppConfig.baseUrl here — that creates a double-URL bug.
class AuthApi {
  final Dio _dio;

  AuthApi(this._dio);

  Future<Map<String, dynamic>> sendOtp(String phone) async {
    try {
      if (AppConfig.debugNetworkLogging) {
        print('[AuthAPI] Sending OTP to ${AppConfig.baseUrl}/auth/send-otp');
        print('[AuthAPI] Phone: $phone');
      }

      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/send-otp',
        data: {'phone': phone},
      );

      if (AppConfig.debugNetworkLogging) {
        print('[AuthAPI] Send OTP Response: ${response.statusCode} - ${response.data}');
      }

      return response.data!;
    } on DioException catch (e) {
      if (AppConfig.debugNetworkLogging) {
        print('[AuthAPI] Send OTP Error: ${e.type}');
        print('[AuthAPI] Message: ${e.message}');
        print('[AuthAPI] Response: ${e.response?.data}');
        print('[AuthAPI] BaseURL: ${AppConfig.baseUrl}');
      }
      rethrow;
    } catch (e) {
      if (AppConfig.debugNetworkLogging) {
        print('[AuthAPI] Unexpected error: $e');
      }
      rethrow;
    }
  }

  /// Extract the dev-only OTP from the gateway's sendOtp response. The
  /// auth-service attaches `devOtp` to the response when NODE_ENV is not
  /// 'production' so the developer can see the code without waiting on
  /// a real SMS provider. In production this is always `null`.
  ///
  /// The response shape is `{ success: true, data: { message, devOtp? } }`
  /// (the `ResponseTransformInterceptor` wraps the controller's return
  /// value), so we walk into `data` before reading `devOtp`.
  String? extractDevOtp(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map<String, dynamic>) {
      final otp = data['devOtp'];
      if (otp is String && otp.isNotEmpty) return otp;
    }
    return null;
  }

  Future<Map<String, dynamic>> verifyOtp(
    String phone,
    String otp,
    String? name,
  ) async {
    try {
      if (AppConfig.debugNetworkLogging) {
        print('[AuthAPI] Verifying OTP at ${AppConfig.baseUrl}/auth/verify-otp');
        print('[AuthAPI] Phone: $phone, OTP: $otp, Name: $name');
      }

      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/verify-otp',
        data: {
          'phone': phone,
          'code': otp,
          if (name != null) 'name': name,
        },
      );

      if (AppConfig.debugNetworkLogging) {
        print('[AuthAPI] Verify OTP Response: ${response.statusCode}');
        print('[AuthAPI] User data received: ${response.data?['data']}');
      }

      return response.data!;
    } on DioException catch (e) {
      if (AppConfig.debugNetworkLogging) {
        print('[AuthAPI] Verify OTP Error: ${e.type}');
        print('[AuthAPI] Message: ${e.message}');
        print('[AuthAPI] Response: ${e.response?.data}');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> switchRole(String role) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/switch-role',
      data: {'role': role},
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> refreshToken(String token) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refreshToken': token},
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _dio.get<Map<String, dynamic>>('/auth/profile');
    return response.data!;
  }
}
