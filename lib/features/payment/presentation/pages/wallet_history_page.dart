import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../domain/transaction_model.dart';
import '../providers/payment_provider.dart';
import '../widgets/transaction_tile.dart' hide TransactionType;

class WalletHistoryPage extends ConsumerStatefulWidget {
  const WalletHistoryPage({super.key});

  @override
  ConsumerState<WalletHistoryPage> createState() => _WalletHistoryPageState();
}

class _WalletHistoryPageState extends ConsumerState<WalletHistoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  static const _tabs = <_HistoryTab>[
    _HistoryTab(AppStrings.filterAll, null),
    _HistoryTab(AppStrings.walletHistoryDeposits, TransactionType.deposit),
    _HistoryTab(AppStrings.walletHistoryWithdraws, TransactionType.withdraw),
    _HistoryTab(AppStrings.walletHistoryEscrow, TransactionType.escrowHold),
    _HistoryTab(AppStrings.walletHistoryCommission, TransactionType.commission),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final txnsAsync = ref.watch(transactionsProvider);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: HamyarAppBar(
          title: AppStrings.walletHistory,
          bottom: TabBar(
            controller: _tabController,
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
            tabs: _tabs.map((t) => Tab(text: t.label)).toList(),
          ),
        ),
        body: txnsAsync.when(
          loading: () => const ShimmerLoading(itemHeight: 64, itemCount: 6),
          error: (e, _) => ErrorRetry(
            onRetry: () =>
                ref.read(transactionsProvider.notifier).refresh(),
          ),
          data: (txns) {
            return TabBarView(
              controller: _tabController,
              children: [
                for (final tab in _tabs)
                  _buildList(context, _filter(txns, tab.filter)),
              ],
            );
          },
        ),
      ),
    );
  }

  List<TransactionModel> _filter(
      List<TransactionModel> txns, TransactionType? type) {
    if (type == null) return txns;
    return txns.where((t) => t.type == type).toList();
  }

  Widget _buildList(BuildContext context, List<TransactionModel> items) {
    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: AppStrings.walletHistoryEmpty,
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(transactionsProvider.notifier).refresh(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _HistoryCard(
          txn: items[i],
          onTap: () => context.push(
            '/wallet/transaction',
            extra: items[i],
          ),
        ),
      ),
    );
  }
}

class _HistoryTab {
  final String label;
  final TransactionType? filter;
  const _HistoryTab(this.label, this.filter);
}

class _HistoryCard extends StatelessWidget {
  final TransactionModel txn;
  final VoidCallback onTap;
  const _HistoryCard({required this.txn, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isPositive = txn.type == TransactionType.deposit ||
        txn.type == TransactionType.escrowRelease ||
        txn.type == TransactionType.escrowReverse;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [AppColors.cardShadow],
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${isPositive ? '+' : '-'} ${NumberFormat('#,###').format(txn.amount.round())}',
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isPositive ? AppColors.success : AppColors.error,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.toman,
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 10,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      txn.description ?? txn.type.label,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          DateFormat('yyyy/MM/dd - HH:mm')
                              .format(txn.createdAt.toLocal()),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 10,
                            color: AppColors.textHint,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _typeColor(txn.type).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            txn.type.label,
                            style: TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 9,
                              color: _typeColor(txn.type),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _typeColor(txn.type).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _typeIcon(txn.type),
                  color: _typeColor(txn.type),
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _typeIcon(TransactionType t) {
    switch (t) {
      case TransactionType.deposit:
        return Icons.arrow_downward_rounded;
      case TransactionType.withdraw:
        return Icons.arrow_upward_rounded;
      case TransactionType.escrowHold:
        return Icons.lock_outline_rounded;
      case TransactionType.escrowRelease:
      case TransactionType.escrowReverse:
        return Icons.lock_open_rounded;
      case TransactionType.commission:
        return Icons.trending_down_rounded;
    }
  }

  Color _typeColor(TransactionType t) {
    switch (t) {
      case TransactionType.deposit:
      case TransactionType.escrowRelease:
      case TransactionType.escrowReverse:
        return AppColors.success;
      case TransactionType.withdraw:
      case TransactionType.commission:
        return AppColors.error;
      case TransactionType.escrowHold:
        return AppColors.warning;
    }
  }
}
