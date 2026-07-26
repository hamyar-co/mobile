import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/auth_state.dart';
import '../../../auth/domain/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/bid_model.dart';
import '../providers/bids_provider.dart';
import '../widgets/create_bid_sheet.dart';

class BidDetailPage extends ConsumerWidget {
  final String requestId;

  const BidDetailPage({super.key, required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bidsAsync = ref.watch(bidsForRequestProvider(requestId));
    final auth = ref.watch(authNotifierProvider);
    final isAmbassador = auth.valueOrNull is AuthStateAuthenticated &&
        (auth.valueOrNull as AuthStateAuthenticated).activeRole ==
            UserRole.ambassador;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              isAmbassador ? 'جزئیات درخواست' : AppStrings.nearbySafirs,
              style: AppTypography.title,
            ),
            Text(
              AppStrings.forYourJob,
              style: AppTypography.caption.copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
      body: bidsAsync.when(
        loading: () => const ShimmerLoading(itemHeight: 80),
        error: (e, _) => ErrorRetry(
          onRetry: () =>
              ref.read(bidsForRequestProvider(requestId).notifier).refresh(),
        ),
        data: (bids) {
          if (bids.isEmpty) {
            return Column(
              children: [
                Expanded(
                  child: EmptyState(
                    icon: isAmbassador
                        ? Icons.add_circle_outline
                        : Icons.people_outline,
                    title: isAmbassador
                        ? 'هنوز پیشنهادی ثبت نشده'
                        : 'سفیری در دسترس نیست',
                    description: isAmbassador
                        ? 'اولین نفری باشید که پیشنهاد می‌دهد'
                        : 'در انتظار پیشنهاد از همیاران هستید',
                  ),
                ),
                _bottomBar(context, ref, isAmbassador),
              ],
            );
          }
          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref
                      .read(bidsForRequestProvider(requestId).notifier)
                      .refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: bids.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (_, i) => _BidTile(
                      bid: bids[i],
                      isCustomer: !isAmbassador,
                      onAccept: isAmbassador
                          ? null
                          : () => _acceptBid(context, ref, bids[i].id),
                    ),
                  ),
                ),
              ),
              _bottomBar(context, ref, isAmbassador),
            ],
          );
        },
      ),
      floatingActionButton: isAmbassador
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateBidSheet(context),
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                AppStrings.createBid,
                style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            )
          : null,
    );
  }

  Widget _bottomBar(
      BuildContext context, WidgetRef ref, bool isAmbassador) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shield, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            AppStrings.paymentSecure,
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }

  Future<void> _acceptBid(
      BuildContext context, WidgetRef ref, String bidId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'تأیید انتخاب همیار',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'Vazirmatn'),
        ),
        content: const Text(
          'آیا مطمئن هستید که می‌خواهید این همیار را انتخاب کنید؟',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'Vazirmatn'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.cancel, style: AppTypography.link),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'بله، انتخاب کن',
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        final repo = ref.read(bidsForRequestProvider(requestId).notifier);
        await repo.refresh();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('همیار با موفقیت انتخاب شد')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('خطا: $e')),
          );
        }
      }
    }
  }

  void _showCreateBidSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateBidSheet(requestId: requestId),
    );
  }
}

class _BidTile extends StatelessWidget {
  final BidModel bid;
  final bool isCustomer;
  final VoidCallback? onAccept;

  const _BidTile({
    required this.bid,
    required this.isCustomer,
    this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    final isPending = bid.status == BidStatus.pending;
    final isAccepted = bid.status == BidStatus.accepted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: isAccepted ? AppColors.primaryLight.withValues(alpha: 0.5) : Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: price + accept button
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '${NumberFormat('#,###').format(bid.price.round())} تومان',
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              if (bid.etaMinutes != null) ...[
                const SizedBox(height: 4),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '${bid.etaMinutes} دقیقه',
                    style: AppTypography.caption,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              if (isCustomer && isPending && onAccept != null)
                SizedBox(
                  width: 90,
                  child: AppButton(
                    label: AppStrings.select,
                    variant: AppButtonVariant.primary,
                    width: 90,
                    onPressed: onAccept,
                  ),
                )
              else if (isAccepted)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'انتخاب شده',
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),

          // Center: info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(bid.ambassadorName, style: AppTypography.title),
                const SizedBox(height: 4),
                if (bid.rating > 0)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (bid.totalJobs > 0)
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '(${bid.totalJobs} کار)',
                            style: AppTypography.caption,
                          ),
                        ),
                      const SizedBox(width: 4),
                      const Icon(Icons.star, color: AppColors.warning, size: 14),
                      const SizedBox(width: 2),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          bid.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                if (bid.message != null && bid.message!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    bid.message!,
                    style: AppTypography.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Right: avatar
          AppAvatar(
            size: 52,
            fallbackInitials: bid.ambassadorName.isNotEmpty
                ? bid.ambassadorName.substring(0, 1)
                : 'س',
          ),
        ],
      ),
    );
  }
}
