import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../domain/notification_model.dart';
import '../providers/notifications_provider.dart';

/// Full notification list page. Pulled from the bell icon in the home header.
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(notificationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.notifications),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.navy,
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(notificationsProvider.notifier).markAllAsRead(),
            child: const Text(
              'خواندن همه',
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 13,
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(notificationsProvider.notifier).refresh(),
        child: notifAsync.when(
          loading: () => const ShimmerLoading(itemHeight: 88, itemCount: 6),
          error: (e, _) => ErrorRetry(
            onRetry: () => ref.read(notificationsProvider.notifier).refresh(),
          ),
          data: (list) {
            if (list.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 100),
                  EmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: AppStrings.noNotifications,
                    description: 'اعلان جدیدی برای شما وجود ندارد',
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: list.length,
              separatorBuilder: (_, __) => const Divider(
                height: 1,
                color: AppColors.border,
                indent: 16,
                endIndent: 16,
              ),
              itemBuilder: (_, i) => _NotificationTile(
                notification: list[i],
                onTap: () {
                  final n = list[i];
                  if (n.isUnread) {
                    ref
                        .read(notificationsProvider.notifier)
                        .markAsRead(n.id);
                  }
                  // Navigate to the relevant screen based on the data payload
                  final data = n.data;
                  if (data != null) {
                    if (data['requestId'] != null) {
                      context.push('/requests/${data['requestId']}');
                    } else if (data['chatId'] != null) {
                      context.push('/chat/${data['chatId']}');
                    }
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  IconData get _icon {
    switch (notification.type) {
      case 'bid':
        return Icons.local_offer_outlined;
      case 'message':
        return Icons.chat_bubble_outline;
      case 'payment':
        return Icons.account_balance_wallet_outlined;
      default:
        return Icons.info_outline;
    }
  }

  Color get _iconColor {
    switch (notification.type) {
      case 'bid':
        return AppColors.primary;
      case 'message':
        return AppColors.info;
      case 'payment':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final time = _formatTime(notification.createdAt);
    return Material(
      color: notification.isUnread
          ? AppColors.primaryLight.withValues(alpha: 0.4)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Unread indicator dot (visual right side = start in RTL)
              if (notification.isUnread)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsetsDirectional.only(top: 6, end: 8),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_icon, color: _iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              // Title + body + time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      textAlign: TextAlign.start,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.body,
                      textAlign: TextAlign.start,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      time,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'هم اکنون';
    if (diff.inMinutes < 60) return '${diff.inMinutes} دقیقه پیش';
    if (diff.inHours < 24) return '${diff.inHours} ساعت پیش';
    if (diff.inDays < 7) return '${diff.inDays} روز پیش';
    return DateFormat('yyyy/MM/dd - HH:mm').format(dt.toLocal());
  }
}
