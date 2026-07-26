import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../l10n/strings.dart';
import '../../domain/transaction_model.dart';
import '../widgets/transaction_tile.dart' hide TransactionType;

class TransactionDetailPage extends ConsumerWidget {
  final TransactionModel transaction;

  const TransactionDetailPage({super.key, required this.transaction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = transaction;
    final isPositive = t.type == TransactionType.deposit ||
        t.type == TransactionType.escrowRelease ||
        t.type == TransactionType.escrowReverse;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const HamyarAppBar(title: AppStrings.txDetails),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            // ─── Header amount card ───
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: isPositive
                    ? AppColors.gradientGreen
                    : AppColors.gradientNavy,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: (isPositive
                            ? AppColors.primary
                            : AppColors.navy)
                        .withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          t.type.label,
                          style: const TextStyle(
                            fontFamily: 'Vazirmatn',
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isPositive ? 'مبلغ واریزی' : 'مبلغ برداشتی',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${isPositive ? '+' : '-'} ${NumberFormat('#,###').format(t.amount.round())}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontFamily: 'Vazirmatn',
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    AppStrings.toman,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // ─── Detail rows ───
            _Section(
              title: 'جزئیات',
              children: [
                _DetailRow(
                  icon: Icons.confirmation_number_outlined,
                  label: AppStrings.txId,
                  value: t.id,
                  canCopy: true,
                ),
                _DetailRow(
                  icon: Icons.category_outlined,
                  label: AppStrings.txType,
                  value: t.type.label,
                ),
                _DetailRow(
                  icon: Icons.check_circle_outline,
                  label: AppStrings.txStatus,
                  value: _statusLabel(t.status),
                  valueColor: _statusColor(t.status),
                ),
                _DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: AppStrings.txDate,
                  value: DateFormat('yyyy/MM/dd - HH:mm:ss')
                      .format(t.createdAt.toLocal()),
                  ltr: true,
                ),
                if (t.description != null && t.description!.isNotEmpty)
                  _DetailRow(
                    icon: Icons.notes_rounded,
                    label: AppStrings.txDescription,
                    value: t.description!,
                  ),
                if (t.referenceId != null && t.referenceId!.isNotEmpty)
                  _DetailRow(
                    icon: Icons.link_rounded,
                    label: AppStrings.txReference,
                    value: t.referenceId!,
                    ltr: true,
                    canCopy: true,
                  ),
                _DetailRow(
                  icon: Icons.account_balance_wallet_outlined,
                  label: AppStrings.txWallet,
                  value: t.walletId,
                  ltr: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // ─── Status timeline (static for now) ───
            _Section(
              title: 'وضعیت',
              children: [
                _TimelineRow(
                  icon: Icons.check_circle,
                  color: AppColors.success,
                  title: t.status == 'pending' ? 'در انتظار پردازش' : 'تکمیل شده',
                  subtitle: DateFormat('yyyy/MM/dd - HH:mm')
                      .format(t.createdAt.toLocal()),
                  isLast: t.status != 'pending',
                ),
                if (t.status == 'pending')
                  _TimelineRow(
                    icon: Icons.hourglass_bottom_rounded,
                    color: AppColors.warning,
                    title: 'در انتظار تأیید',
                    subtitle: 'معمولاً کمتر از ۲۴ ساعت',
                    isLast: true,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'completed':
        return AppStrings.txCompleted;
      case 'pending':
        return AppStrings.txPending;
      case 'failed':
        return AppStrings.txFailed;
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'failed':
        return AppColors.error;
      default:
        return AppColors.textHint;
    }
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              title,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textHint,
              ),
            ),
          ),
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              const Padding(
                padding: EdgeInsetsDirectional.only(start: 16),
                child: Divider(height: 1, color: AppColors.border),
              ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool ltr;
  final bool canCopy;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
    this.canCopy = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (canCopy)
            IconButton(
              icon: const Icon(
                Icons.copy_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              tooltip: AppStrings.txCopyId,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(AppStrings.txCopied)),
                );
              },
            ),
          Expanded(
            child: ltr
                ? Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      value,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 13,
                        color: valueColor ?? AppColors.navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : Text(
                    value,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 13,
                      color: valueColor ?? AppColors.navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          Text(
            '$label:',
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 12,
              color: AppColors.textHint,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 16),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool isLast;

  const _TimelineRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 11,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 24,
                  margin: const EdgeInsets.only(top: 4),
                  color: AppColors.border,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
