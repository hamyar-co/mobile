import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'dart:async';
import '../../../../core/config/demo_mode_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/auth_state.dart';
import '../../../auth/domain/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import '../../../requests/domain/request_model.dart' as domain;
import '../../../requests/presentation/providers/requests_provider.dart';
import '../../../requests/presentation/widgets/request_card.dart';
import '../../../requests/presentation/widgets/request_status_chip.dart' as chip;

/// Minimal, role-aware home page.
///
/// Customer: greeting + quick CTA + categories + recent requests
/// Ambassador: greeting + available jobs nearby + active orders + earnings
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final role = auth.valueOrNull is AuthStateAuthenticated
        ? (auth.valueOrNull as AuthStateAuthenticated).activeRole
        : UserRole.customer;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const HamyarAppBar(
          title: 'همیار',
          showBack: false,
          centerTitle: true,
        ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _DemoModeBanner(visible: ref.watch(demoModeProvider)),
              ),
              SliverToBoxAdapter(child: _Header(role: role)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: role == UserRole.ambassador
                      ? const _AmbassadorHero()
                      : const _CustomerHero(),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: _SectionTitle(
                    title: role == UserRole.ambassador
                        ? 'سفارش‌های فعال'
                        : 'درخواست‌های اخیر',
                    actionLabel: 'مشاهده همه',
                    onAction: () => context.push('/requests'),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: _buildRecentRequestsSliver(context, ref, role),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentRequestsSliver(
      BuildContext context, WidgetRef ref, UserRole role) {
    final requestsAsync = ref.watch(requestsListProvider);
    return requestsAsync.when(
      loading: () => const SliverToBoxAdapter(
        child: ShimmerLoading(itemCount: 2, itemHeight: 88),
      ),
      error: (_, __) => const SliverToBoxAdapter(
        child: EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'خطا در بارگذاری',
          description: 'برای تلاش دوباره صفحه را به پایین بکشید',
        ),
      ),
      data: (state) {
        final activeStatuses = {
          domain.RequestStatus.open,
          domain.RequestStatus.bidding,
          domain.RequestStatus.accepted,
          domain.RequestStatus.inProgress,
          domain.RequestStatus.pendingConfirmation,
        };
        final recent = state.requests
            .where((r) => activeStatuses.contains(r.status))
            .take(3)
            .toList();
        if (recent.isEmpty) {
          return const SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.inbox_outlined,
              title: 'درخواستی یافت نشد',
              description: 'هنوز درخواستی ثبت نکرده‌اید. اولین درخواست را ثبت کنید.',
            ),
          );
        }
        return SliverList.separated(
          itemCount: recent.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final r = recent[i];
            return _RequestCardTile(
              serviceType: r.title,
              status: _chipStatus(r.status),
              address: r.originAddress,
              time: DateFormat('yyyy/MM/dd - HH:mm')
                  .format(r.createdAt.toLocal()),
              price: (r.finalPrice ?? r.budgetMin).round(),
              onTap: () => context.push('/requests/${r.id}'),
            );
          },
        );
      },
    );
  }

  chip.RequestStatus _chipStatus(domain.RequestStatus s) {
    switch (s) {
      case domain.RequestStatus.completed:
        return chip.RequestStatus.completed;
      case domain.RequestStatus.cancelled:
      case domain.RequestStatus.pendingCancellation:
      case domain.RequestStatus.expired:
      case domain.RequestStatus.disputed:
        return chip.RequestStatus.cancelled;
      case domain.RequestStatus.open:
      case domain.RequestStatus.bidding:
        return chip.RequestStatus.waiting;
      case domain.RequestStatus.accepted:
      case domain.RequestStatus.inProgress:
      case domain.RequestStatus.pendingConfirmation:
        return chip.RequestStatus.inProgress;
    }
  }
}

// ─── Header ──────────────────────────────────────────────────────────────

class _Header extends ConsumerWidget {
  final UserRole role;
  const _Header({required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final state = auth.valueOrNull;
    final name = state is AuthStateAuthenticated
        ? (state.user?.name ?? 'کاربر همیار')
        : 'کاربر همیار';
    final avatarUrl = state is AuthStateAuthenticated
        ? state.user?.avatarUrl
        : null;
    final initials = name.isNotEmpty
        ? (name.trim().length >= 2
            ? name.trim().substring(0, 2)
            : name.trim().substring(0, 1))
        : '؟';
    final greeting = _greeting();
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
      // RTL: avatar + greeting at start (right), actions at end (left).
      child: Row(
        children: [
          AppAvatar(
            size: 48,
            imageUrl: avatarUrl,
            fallbackInitials: initials,
            borderColor: AppColors.primary,
            borderWidth: 2,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting، $name',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  role == UserRole.ambassador
                      ? 'آماده دریافت سفارش هستید'
                      : 'امروز چه کاری برات انجام بدم؟',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const _NotificationBell(),
          const SizedBox(width: 4),
          const _LiveUpdatesToggle(),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 5) return 'شب بخیر';
    if (h < 12) return 'صبح بخیر';
    if (h < 18) return 'بعدازظهر بخیر';
    return 'عصر بخیر';
  }
}

// ─── Customer hero card ──────────────────────────────────────────────────

class _CustomerHero extends StatelessWidget {
  const _CustomerHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.gradientGreen,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.task_alt_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'درخواست جدید ثبت کن',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'همیار مناسب رو در چند دقیقه پیدا کن',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text(
                    AppStrings.createRequestBtn,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () => context.push('/requests/create'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Ambassador hero card ────────────────────────────────────────────────

class _AmbassadorHero extends StatelessWidget {
  const _AmbassadorHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.gradientNavy,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A2744).withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'سفارش‌های جدید اطرافت',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'پیشنهاد بفرست و درآمدت رو افزایش بده',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  icon: const Icon(Icons.search_rounded, size: 18),
                  label: const Text(
                    'جستجوی سفارش',
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () => context.push('/requests'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section title row ───────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionTitle({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TextButton(
          onPressed: onAction,
          child: Text(
            actionLabel,
            style: AppTypography.link.copyWith(fontSize: 12),
          ),
        ),
        const Spacer(),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
      ],
    );
  }
}

// ─── Request card tile ───────────────────────────────────────────────────

class _RequestCardTile extends StatelessWidget {
  final String serviceType;
  final chip.RequestStatus status;
  final String? address;
  final String time;
  final int price;
  final VoidCallback onTap;

  const _RequestCardTile({
    required this.serviceType,
    required this.status,
    required this.address,
    required this.time,
    required this.price,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [AppColors.cardShadow],
        ),
        child: Row(
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$price ت',
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    serviceType,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    address ?? '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            chip.RequestStatusChip(status: status),
          ],
        ),
      ),
    );
  }
}

// ─── Live updates toggle (ON / OFF) ───────────────────────────────────────

final _liveUpdatesProvider = StateProvider<bool>((ref) => true);

class _LiveUpdatesToggle extends ConsumerStatefulWidget {
  const _LiveUpdatesToggle();

  @override
  ConsumerState<_LiveUpdatesToggle> createState() =>
      _LiveUpdatesToggleState();
}

class _LiveUpdatesToggleState extends ConsumerState<_LiveUpdatesToggle> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!mounted) return;
      ref.read(requestsListProvider.notifier).refresh();
    });
  }

  void _stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Widget build(BuildContext context) {
    final isOn = ref.watch(_liveUpdatesProvider);

    ref.listen<bool>(_liveUpdatesProvider, (prev, next) {
      if (next) {
        _startPolling();
        ref.read(requestsListProvider.notifier).refresh();
      } else {
        _stopPolling();
      }
    });
    if (isOn && _timer == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startPolling());
    }

    return Tooltip(
      message: isOn ? 'بروزرسانی خودکار فعال' : 'بروزرسانی خودکار غیرفعال',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(
            value: isOn,
            onChanged: (v) =>
                ref.read(_liveUpdatesProvider.notifier).state = v,
            activeColor: AppColors.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          const SizedBox(width: 4),
          Text(
            isOn ? 'روشن' : 'خاموش',
            style: TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 11,
              color: isOn ? AppColors.primary : AppColors.textHint,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 2),
          Icon(
            isOn ? Icons.sync_rounded : Icons.sync_disabled_rounded,
            size: 16,
            color: isOn ? AppColors.primary : AppColors.textHint,
          ),
        ],
      ),
    );
  }
}

// ─── Notification bell (with unread badge) ───────────────────────────────

class _NotificationBell extends ConsumerWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifState = ref.watch(notificationsProvider);
    final unread =
        notifState.valueOrNull?.where((n) => n.readAt == null).length ?? 0;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded),
          onPressed: () => context.push('/notifications'),
          color: AppColors.navy,
        ),
        if (unread > 0)
          PositionedDirectional(
            top: 6,
            end: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 1,
              ),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1),
              ),
              constraints:
                  const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                unread > 99 ? '99+' : '$unread',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Demo-mode banner ───────────────────────────────────────────────────

class _DemoModeBanner extends StatelessWidget {
  final bool visible;
  const _DemoModeBanner({required this.visible});

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFF59E0B),
          width: 0.5,
        ),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.science_outlined,
            size: 16,
            color: Color(0xFFB45309),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'حالت دمو — داده‌های نمایشی',
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB45309),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
