import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../config/app_config.dart';
import '../config/demo_mode_controller.dart';

final socketServiceProvider = Provider<SocketService>((ref) {
  return SocketService(ref);
});

class SocketService {
  final Ref _ref;
  IO.Socket? _socket;

  void Function(Map<String, dynamic>)? onNewMessage;
  void Function(String chatId, String userId)? onTyping;
  void Function(Map<String, dynamic>)? onBidNew;
  void Function(Map<String, dynamic>)? onRequestStatus;

  SocketService(this._ref);

  IO.Socket? get socket => _socket;
  bool get isConnected => _socket?.connected ?? false;
  bool get _isDemo => _ref.read(demoModeProvider);

  void connect(String token) {
    if (_isDemo || token.startsWith('demo_')) return;

    disconnect();

    _socket = IO.io(
      AppConfig.socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .setReconnectionAttempts(10)
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(30000)
          .build(),
    );

    _socket!.onConnect((_) {
      print('[Socket] Connected');
    });

    _socket!.onDisconnect((_) {
      print('[Socket] Disconnected');
    });

    _socket!.onConnectError((data) {
      print('[Socket] Connection error: $data');
    });

    _socket!.onReconnect((_) {
      print('[Socket] Reconnected');
    });

    _registerEventHandlers();
  }

  void _registerEventHandlers() {
    _socket!.on('message:new', (data) {
      final map = _toMap(data);
      onNewMessage?.call(map);
    });

    _socket!.on('chat:typing', (data) {
      final map = _toMap(data);
      onTyping?.call(
        map['chatId'] as String? ?? '',
        map['userId'] as String? ?? '',
      );
    });

    _socket!.on('bid:new', (data) {
      final map = _toMap(data);
      onBidNew?.call(map);
    });

    _socket!.on('request:status', (data) {
      final map = _toMap(data);
      onRequestStatus?.call(map);
    });
  }

  void joinChat(String chatId) {
    _socket?.emit('chat:join', {'chatId': chatId});
  }

  void sendMessage(String chatId, String content) {
    _socket?.emit('message:send', {
      'chatId': chatId,
      'content': content,
      'type': 'text',
    });
  }

  void sendTyping(String chatId) {
    _socket?.emit('chat:typing', {'chatId': chatId});
  }

  void reconnect(String newToken) {
    disconnect();
    connect(newToken);
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.clearListeners();
    _socket = null;
  }

  Map<String, dynamic> _toMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return {};
  }
}
