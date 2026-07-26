import 'package:dio/dio.dart';
import '../../storage/app_storage.dart';

class AuthInterceptor extends Interceptor {
  final Dio _dio;
  final AppStorage _secureStorage;

  AuthInterceptor(this._dio, this._secureStorage);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        try {
          // Use relative path — Dio's baseUrl is prepended automatically
          final response = await _dio.post<Map<String, dynamic>>(
            '/auth/refresh',
            data: {'refreshToken': refreshToken},
          );
          final data = response.data?['data'] as Map<String, dynamic>?;
          final newToken = data?['accessToken'] as String?;
          if (newToken != null) {
            await _secureStorage.saveAccessToken(newToken);
            final retryOptions = err.requestOptions;
            retryOptions.headers['Authorization'] = 'Bearer $newToken';
            final retryResponse = await _dio.fetch<dynamic>(retryOptions);
            handler.resolve(retryResponse);
            return;
          }
        } catch (_) {
          await _secureStorage.clear();
        }
      } else {
        await _secureStorage.clear();
      }
    }
    handler.next(err);
  }
}
