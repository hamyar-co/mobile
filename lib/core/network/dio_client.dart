import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';
import '../storage/secure_storage.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/network_error_interceptor.dart';
import 'interceptors/version_interceptor.dart';

final dioClientProvider = Provider<Dio>((ref) {
  final secureStorage = ref.read(secureStorageProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: AppConfig.requestTimeout,
      receiveTimeout: AppConfig.requestTimeout,
      sendTimeout: AppConfig.requestTimeout,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'X-API-Version': AppConfig.apiVersion,
        'Accept-Language': 'fa',
      },
    ),
  );

  dio.interceptors.addAll([
    AuthInterceptor(dio, secureStorage),
    VersionInterceptor(),
    NetworkErrorInterceptor(ref),
    LogInterceptor(
      requestBody: AppConfig.debugNetworkLogging,
      responseBody: AppConfig.debugNetworkLogging,
      requestHeader: false,
      responseHeader: false,
      error: false,
      logPrint: (o) => print('[DIO] $o'),
    ),
  ]);

  return dio;
});
