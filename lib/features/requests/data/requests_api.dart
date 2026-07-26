import 'package:dio/dio.dart';

class RequestsApi {
  final Dio _dio;
  RequestsApi(this._dio);

  Future<Map<String, dynamic>> getRequests({
    int page = 1,
    int limit = 20,
    String? status,
    String? category,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (status != null) params['status'] = status;
    if (category != null) params['category'] = category;
    final r = await _dio.get<Map<String, dynamic>>('/requests', queryParameters: params);
    return r.data!;
  }

  Future<Map<String, dynamic>> getRequest(String id) async {
    final r = await _dio.get<Map<String, dynamic>>('/requests/$id');
    return r.data!;
  }

  Future<Map<String, dynamic>> createRequest(Map<String, dynamic> data) async {
    final r = await _dio.post<Map<String, dynamic>>('/requests', data: data);
    return r.data!;
  }

  Future<Map<String, dynamic>> updateRequest(String id, Map<String, dynamic> data) async {
    final r = await _dio.patch<Map<String, dynamic>>('/requests/$id', data: data);
    return r.data!;
  }

  Future<Map<String, dynamic>> cancelRequest(String id, {String? reason}) async {
    final r = await _dio.patch<Map<String, dynamic>>(
      '/requests/$id/cancel',
      data: {if (reason != null) 'reason': reason},
    );
    return r.data!;
  }

  Future<Map<String, dynamic>> getBidsForRequest(String requestId) async {
    final r = await _dio.get<Map<String, dynamic>>('/requests/$requestId/bids');
    return r.data!;
  }
}
