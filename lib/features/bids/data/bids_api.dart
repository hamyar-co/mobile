import 'package:dio/dio.dart';

class BidsApi {
  final Dio _dio;
  BidsApi(this._dio);

  Future<Map<String, dynamic>> createBid(Map<String, dynamic> data) async {
    final r = await _dio.post<Map<String, dynamic>>('/bids', data: data);
    return r.data!;
  }

  Future<Map<String, dynamic>> getBidsForRequest(String requestId) async {
    final r = await _dio.get<Map<String, dynamic>>('/requests/$requestId/bids');
    return r.data!;
  }

  Future<Map<String, dynamic>> getBid(String id) async {
    final r = await _dio.get<Map<String, dynamic>>('/bids/$id');
    return r.data!;
  }

  Future<Map<String, dynamic>> acceptBid(String id) async {
    final r = await _dio.post<Map<String, dynamic>>('/bids/$id/accept');
    return r.data!;
  }

  Future<Map<String, dynamic>> rejectBid(String id) async {
    final r = await _dio.post<Map<String, dynamic>>('/bids/$id/reject');
    return r.data!;
  }
}
