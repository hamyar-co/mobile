import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/notifications_repository.dart';
import '../../domain/notification_model.dart';

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<NotificationModel>>(
  NotificationsNotifier.new,
);

class NotificationsNotifier
    extends AsyncNotifier<List<NotificationModel>> {
  @override
  Future<List<NotificationModel>> build() async {
    final repository = ref.read(notificationsRepositoryProvider);
    return repository.getNotifications();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(notificationsRepositoryProvider);
      state = AsyncValue.data(await repository.getNotifications());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markAsRead(String id) async {
    final repository = ref.read(notificationsRepositoryProvider);
    await repository.markAsRead(id);
    // Optimistic local update
    final current = state.valueOrNull ?? const <NotificationModel>[];
    state = AsyncValue.data(current
        .map((n) => n.id == id
            ? NotificationModel(
                id: n.id,
                userId: n.userId,
                type: n.type,
                title: n.title,
                body: n.body,
                data: n.data,
                readAt: DateTime.now(),
                createdAt: n.createdAt,
              )
            : n)
        .toList());
  }

  Future<void> markAllAsRead() async {
    final current = state.valueOrNull ?? const <NotificationModel>[];
    for (final n in current.where((n) => n.readAt == null)) {
      try {
        await markAsRead(n.id);
      } catch (_) {}
    }
  }
}
