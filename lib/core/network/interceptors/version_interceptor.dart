import 'package:dio/dio.dart';
import '../../config/app_config.dart';

class VersionInterceptor extends Interceptor {
  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final apiVersion = response.headers.value('X-API-Version');
    if (apiVersion != null && apiVersion != AppConfig.apiVersion) {
      // Force update needed - trigger dialog
      print('[VERSION] API version mismatch: app=${AppConfig.apiVersion}, api=$apiVersion');
    }
    handler.next(response);
  }
}
