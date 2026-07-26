import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/config/demo_data.dart';
import '../../../core/config/demo_mode_controller.dart';
import '../../../core/network/dio_client.dart';
import '../domain/chat_model.dart';
import 'chat_api.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final dio = ref.read(dioClientProvider);
  return ChatRepository(ChatApi(dio), ref);
});

class ChatRepository {
  final ChatApi _api;
  final Ref _ref;

  ChatRepository(this._api, this._ref);

  bool get _isDemo => _ref.read(demoModeProvider);

  Future<List<ChatModel>> getChats() async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return DemoData.chats().map(ChatModel.fromJson).toList();
    }
    final response = await _api.getChats();
    final data = response['data'] as List<dynamic>;
    return data
        .map((e) => ChatModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ChatMessagesResult> getMessages(
    String chatId, {
    int page = 1,
    int limit = 50,
  }) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final rows = DemoData.messages(chatId);
      return ChatMessagesResult(
        messages: rows.map(MessageModel.fromJson).toList(),
        total: rows.length,
        page: page,
      );
    }
    final response = await _api.getMessages(chatId, page: page, limit: limit);
    final data = response['data'] as List<dynamic>;
    final meta = response['meta'] as Map<String, dynamic>?;
    return ChatMessagesResult(
      messages: data
          .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: meta?['total'] as int? ?? data.length,
      page: meta?['page'] as int? ?? page,
    );
  }

  Future<MessageModel> sendMessage(
    String chatId,
    Map<String, dynamic> data,
  ) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return MessageModel.fromJson({
        'id': 'demo-msg-${DateTime.now().millisecondsSinceEpoch}',
        'chatId': chatId,
        'senderId': AppConfig.mockUserId,
        'content': data['content'],
        'type': data['type'] ?? 'text',
        'createdAt': DateTime.now().toIso8601String(),
        'currentUserId': AppConfig.mockUserId,
      });
    }
    final response = await _api.sendMessage(chatId, data);
    final responseData = response['data'] as Map<String, dynamic>;
    return MessageModel.fromJson(responseData);
  }

  Future<void> markAsRead(String chatId) async {
    if (_isDemo) return;
    await _api.markAsRead(chatId);
  }
}

class ChatMessagesResult {
  final List<MessageModel> messages;
  final int total;
  final int page;

  const ChatMessagesResult({
    required this.messages,
    required this.total,
    required this.page,
  });
}
