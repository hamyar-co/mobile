import 'package:dio/dio.dart';

class LandingApi {
  final Dio _dio;
  LandingApi(this._dio);

  Future<Map<String, dynamic>> getLandingSections() async {
    final r = await _dio.get<Map<String, dynamic>>('/landing');
    return r.data!;
  }

  Future<Map<String, dynamic>> getLandingSection(String section) async {
    final r = await _dio.get<Map<String, dynamic>>('/landing/$section');
    return r.data!;
  }
}
