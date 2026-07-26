import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/demo_mode_controller.dart';

final _networkErrorProvider = StateProvider<String?>((ref) => null);

String? peekNetworkError(Ref ref) => ref.read(_networkErrorProvider);

class NetworkErrorInterceptor extends Interceptor {
  final Ref _ref;

  NetworkErrorInterceptor(this._ref);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final isLive = !_ref.read(demoModeProvider);
    if (isLive) {
      _ref.read(_networkErrorProvider.notifier).state = _friendlyMessage(err);
    }
    handler.next(err);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _ref.read(_networkErrorProvider.notifier).state = null;
    handler.next(response);
  }

  String? _friendlyMessage(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return 'اتصال به سرور بیش از حد طول کشید';
    }
    if (err.type == DioExceptionType.connectionError) {
      return 'سرور در دسترس نیست';
    }
    final code = err.response?.statusCode;
    if (code == 401) return 'نشست شما منقضی شده است — لطفاً دوباره وارد شوید';
    if (code == 403) return 'دسترسی غیرمجاز';
    if (code == 404) return 'مورد یافت نشد';
    if (code != null && code >= 500) return 'خطای سرور — لطفاً بعداً تلاش کنید';
    return null;
  }
}
