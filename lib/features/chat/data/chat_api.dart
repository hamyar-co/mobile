import 'package:dio/dio.dart';

class ChatApi {
  final Dio _dio;
  ChatApi(this._dio);

  Future<Map<String, dynamic>> getChats() async {
    final r = await _dio.get<Map<String, dynamic>>('/chats');
    return r.data!;
  }

  Future<Map<String, dynamic>> getMessages(
    String chatId, {
    int page = 1,
    int limit = 50,
  }) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/chats/$chatId/messages',
      queryParameters: {'page': page, 'limit': limit},
    );
    return r.data!;
  }

  Future<Map<String, dynamic>> sendMessage(
    String chatId,
    Map<String, dynamic> data,
  ) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/chats/$chatId/messages',
      data: data,
    );
    return r.data!;
  }

  Future<Map<String, dynamic>> markAsRead(String chatId) async {
    final r = await _dio.patch<Map<String, dynamic>>('/chats/$chatId/read');
    return r.data!;
  }
}
