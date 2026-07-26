import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../domain/request_model.dart' as domain;
import '../providers/requests_provider.dart';
import '../widgets/request_status_chip.dart' as chip;

class RequestListPage extends ConsumerStatefulWidget {
  const RequestListPage({super.key});

  @override
  ConsumerState<RequestListPage> createState() => _RequestListPageState();
}

class _RequestListPageState extends ConsumerState<RequestListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Tab definitions (ordered by importance)
  static const _tabs = <_TabDef>[
    _TabDef('همه', _StatusFilter.all, Icons.list_alt_rounded),
    _TabDef('فعال', _StatusFilter.active, Icons.bolt_rounded),
    _TabDef('تکمیل شده', _StatusFilter.completed, Icons.check_circle_rounded),
    _TabDef('لغو شده', _StatusFilter.cancelled, Icons.cancel_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(_handleTabChange);
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(requestsListProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const HamyarAppBar(title: AppStrings.myRequests),
        body: requestsAsync.when(
          loading: () => const ShimmerLoading(),
          error: (e, _) => ErrorRetry(
            onRetry: () => ref.read(requestsListProvider.notifier).refresh(),
          ),
          data: (state) {
            final counts = _countsFor(state.requests);
            final filter = _tabs[_tabController.index].filter;
            final filtered =
                state.requests.where((r) => filter.matches(r.status)).toList();
            return Column(
              children: [
                _TabBar(
                  controller: _tabController,
                  tabs: _tabs,
                  counts: counts,
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () =>
                        ref.read(requestsListProvider.notifier).refresh(),
                    child: _buildList(context, filtered, filter),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<domain.RequestModel> items,
    _StatusFilter filter,
  ) {
    if (items.isEmpty) {
      final empty = switch (filter) {
        _StatusFilter.active => (
            'درخواست فعالی ندارید',
            'هنوز درخواست بازی ثبت نکرده‌اید'
          ),
        _StatusFilter.completed => (
            'درخواست تکمیل‌شده‌ای نیست',
            'پس از اتمام کارها اینجا نمایش داده می‌شوند'
          ),
        _StatusFilter.cancelled => (
            'درخواست لغوشده‌ای نیست',
            'لغوها و موارد منقضی اینجا می‌آیند'
          ),
        _StatusFilter.all => (AppStrings.noRequests, AppStrings.noRequestsDesc),
      };
      return ListView(
        children: [
          const SizedBox(height: 100),
          EmptyState(
            icon: Icons.inbox_rounded,
            title: empty.$1,
            description: empty.$2,
          ),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final r = items[i];
        return _RequestListCard(
          request: r,
          onTap: () => context.push('/requests/${r.id}'),
        );
      },
    );
  }

  Map<int, int> _countsFor(List<domain.RequestModel> requests) {
    final counts = <int, int>{};
    for (var i = 0; i < _tabs.length; i++) {
      final t = _tabs[i];
      counts[i] = requests.where((r) => t.filter.matches(r.status)).length;
    }
    return counts;
  }
}

class _TabDef {
  final String label;
  final _StatusFilter filter;
  final IconData icon;
  const _TabDef(this.label, this.filter, this.icon);
}

enum _StatusFilter { active, completed, cancelled, all }

extension on _StatusFilter {
  bool matches(domain.RequestStatus s) {
    switch (this) {
      case _StatusFilter.active:
        return s.isActive;
      case _StatusFilter.completed:
        return s.isCompleted;
      case _StatusFilter.cancelled:
        return s.isCancelled;
      case _StatusFilter.all:
        return true;
    }
  }
}

class _TabBar extends StatelessWidget {
  final TabController controller;
  final List<_TabDef> tabs;
  final Map<int, int> counts;

  const _TabBar({
    required this.controller,
    required this.tabs,
    required this.counts,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        labelColor: AppColors.navy,
        unselectedLabelColor: AppColors.textHint,
        labelStyle: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          for (var i = 0; i < tabs.length; i++)
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    margin: const EdgeInsetsDirectional.only(start: 6),
                    decoration: BoxDecoration(
                      color: i == controller.index
                          ? AppColors.primary
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${counts[i] ?? 0}',
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: i == controller.index
                            ? Colors.white
                            : AppColors.textHint,
                      ),
                    ),
                  ),
                  Text(tabs[i].label),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RequestListCard extends StatelessWidget {
  final domain.RequestModel request;
  final VoidCallback onTap;
  const _RequestListCard({required this.request, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [AppColors.cardShadow],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 14),
            child: Row(
              children: [
                const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.textHint,
                  size: 20,
                ),
                const SizedBox(width: 8),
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
                      '${(request.finalPrice ?? request.budgetMin).round()} ت',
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
                      Row(
                        children: [
                          chip.RequestStatusChip(
                            status: _chipFor(request.status),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              request.title,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 12,
                            color: AppColors.textHint,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              request.originAddress,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              DateFormat('MM/dd - HH:mm')
                                  .format(request.createdAt.toLocal()),
                              style: const TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 10,
                                color: AppColors.textHint,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  chip.RequestStatus _chipFor(domain.RequestStatus s) {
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
