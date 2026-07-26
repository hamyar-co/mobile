import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/chat_repository.dart';
import '../../domain/chat_model.dart';

final chatListProvider =
    AsyncNotifierProvider<ChatListNotifier, List<ChatModel>>(
  ChatListNotifier.new,
);

class ChatListNotifier extends AsyncNotifier<List<ChatModel>> {
  @override
  Future<List<ChatModel>> build() async {
    final repository = ref.read(chatRepositoryProvider);
    return repository.getChats();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    final repository = ref.read(chatRepositoryProvider);
    state = AsyncValue.data(await repository.getChats());
  }

  void addMessage(String chatId, MessageModel message) {
    final chats = state.valueOrNull ?? [];
    final index = chats.indexWhere((c) => c.id == chatId);
    if (index >= 0) {
      final updated = chats[index];
      final newChats = [
        ChatModel(
          id: updated.id,
          otherUserId: updated.otherUserId,
          otherUserName: updated.otherUserName,
          otherUserAvatar: updated.otherUserAvatar,
          lastMessage: message.content,
          lastMessageAt: message.createdAt,
          unreadCount: updated.unreadCount + 1,
        ),
        ...chats.where((c) => c.id != chatId),
      ];
      state = AsyncValue.data(newChats);
    }
  }
}

final chatMessagesProvider = AsyncNotifierProvider.family<
    ChatMessagesNotifier,
    List<MessageModel>,
    String>(
  ChatMessagesNotifier.new,
);

class ChatMessagesNotifier extends FamilyAsyncNotifier<List<MessageModel>, String> {
  @override
  Future<List<MessageModel>> build(String chatId) async {
    final repository = ref.read(chatRepositoryProvider);
    final result = await repository.getMessages(chatId);
    return result.messages;
  }

  Future<void> refresh() async {
    final chatId = arg;
    state = const AsyncValue.loading();
    final repository = ref.read(chatRepositoryProvider);
    final result = await repository.getMessages(chatId);
    state = AsyncValue.data(result.messages);
  }

  void addMessage(MessageModel message) {
    final messages = state.valueOrNull ?? [];
    state = AsyncValue.data([...messages, message]);
  }

  Future<void> sendMessage(String chatId, String content) async {
    final repository = ref.read(chatRepositoryProvider);
    final message = await repository.sendMessage(chatId, {
      'content': content,
      'type': 'text',
    });
    addMessage(message);
  }
}
