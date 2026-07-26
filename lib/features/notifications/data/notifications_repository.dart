import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/demo_mode_controller.dart';
import '../../../../core/network/dio_client.dart';
import '../domain/notification_model.dart';

class NotificationsRepository {
  final Ref ref;
  NotificationsRepository(this.ref);

  bool get _isDemo => ref.read(demoModeProvider);

  Future<List<NotificationModel>> getNotifications({
    int page = 1,
    int limit = 50,
  }) async {
    if (_isDemo) return const [];

    final dio = ref.read(dioClientProvider);
    final res = await dio.get<Map<String, dynamic>>(
      '/notifications',
      queryParameters: {'page': page, 'limit': limit},
    );
    final data = res.data?['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(NotificationModel.fromJson)
          .toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .whereType<Map<String, dynamic>>()
          .map(NotificationModel.fromJson)
          .toList();
    }
    return const [];
  }

  Future<void> markAsRead(String id) async {
    if (_isDemo) return;
    final dio = ref.read(dioClientProvider);
    await dio.post<void>('/notifications/$id/read');
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref),
);
