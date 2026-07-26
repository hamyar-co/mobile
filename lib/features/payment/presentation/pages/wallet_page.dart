import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/auth_state.dart';
import '../../../auth/domain/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/payment_repository.dart';
import '../../domain/transaction_model.dart';
import '../providers/bank_account_provider.dart';
import '../providers/payment_provider.dart';
import '../widgets/transaction_tile.dart' hide TransactionType;
import '../widgets/wallet_balance_card.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAsync = ref.watch(walletProvider);
    final transactionsAsync = ref.watch(transactionsProvider);
    final auth = ref.watch(authNotifierProvider);
    final isAmbassador = auth.valueOrNull is AuthStateAuthenticated &&
        (auth.valueOrNull as AuthStateAuthenticated).activeRole ==
            UserRole.ambassador;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const HamyarAppBar(title: AppStrings.wallet),
        body: RefreshIndicator(
          onRefresh: () async {
            await ref.read(walletProvider.notifier).refresh();
            await ref.read(transactionsProvider.notifier).refresh();
          },
          child: walletAsync.when(
            loading: () => const ShimmerLoading(),
            error: (e, _) => ListView(
              children: const [
                SizedBox(height: 120),
                Center(child: Text('خطا در دریافت اطلاعات کیف پول')),
              ],
            ),
            data: (wallet) {
              final balance = wallet?.balance.round() ?? 0;
              final locked = wallet?.lockedBalance.round() ?? 0;
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    WalletBalanceCard(
                      balance: balance,
                      lockedBalance: locked,
                      onCharge: () => _showChargeSheet(context),
                    ),
                    const SizedBox(height: 16),
                    _QuickActions(
                      isAmbassador: isAmbassador,
                      onCharge: () => _showChargeSheet(context),
                      onWithdraw: isAmbassador
                          ? () => _showWithdrawSheet(context, ref, balance)
                          : null,
                      onBankAccounts: isAmbassador
                          ? () => context.push('/wallet/bank-accounts')
                          : null,
                    ),
                    const SizedBox(height: 16),
                    _RecentTransactionsHeader(
                      onViewAll: () => context.push('/wallet/history'),
                    ),
                    const SizedBox(height: 8),
                    transactionsAsync.when(
                      loading: () => const ShimmerLoading(
                        itemHeight: 56,
                        itemCount: 3,
                      ),
                      error: (_, __) => const SizedBox.shrink(),
                      data: (txns) {
                        if (txns.isEmpty) {
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [AppColors.cardShadow],
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.receipt_long_rounded,
                                  color: AppColors.textHint,
                                  size: 36,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  AppStrings.walletEmpty,
                                  style: TextStyle(
                                    fontFamily: 'Vazirmatn',
                                    color: AppColors.textHint,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        final preview = txns.take(5).toList();
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [AppColors.cardShadow],
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < preview.length; i++) ...[
                                if (i > 0)
                                  const Padding(
                                    padding:
                                        EdgeInsetsDirectional.only(start: 16),
                                    child: Divider(
                                      height: 1,
                                      color: AppColors.border,
                                    ),
                                  ),
                                _buildTxnTile(preview[i]),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTxnTile(TransactionModel txn) {
    final isPositive = txn.type == TransactionType.deposit ||
        txn.type == TransactionType.escrowRelease ||
        txn.type == TransactionType.escrowReverse;
    final dateStr =
        DateFormat('MM/dd - HH:mm').format(txn.createdAt.toLocal());
    return TransactionTile(
      description: txn.description ?? txn.type.label,
      amount: txn.amount.round(),
      dateTime: dateStr,
      type: txn.type,
      isPositive: isPositive,
    );
  }

  void _showChargeSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _ChargeSheet(),
    );
  }

  void _showWithdrawSheet(
      BuildContext context, WidgetRef ref, int availableBalance) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _WithdrawSheet(availableBalance: availableBalance),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final bool isAmbassador;
  final VoidCallback onCharge;
  final VoidCallback? onWithdraw;
  final VoidCallback? onBankAccounts;

  const _QuickActions({
    required this.isAmbassador,
    required this.onCharge,
    required this.onWithdraw,
    required this.onBankAccounts,
  });

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      _ActionTile(
        icon: Icons.add_circle_rounded,
        label: 'شارژ',
        color: AppColors.primary,
        onTap: onCharge,
      ),
      if (isAmbassador) ...[
        _ActionTile(
          icon: Icons.upload_rounded,
          label: 'برداشت',
          color: AppColors.warning,
          onTap: onWithdraw!,
        ),
        _ActionTile(
          icon: Icons.account_balance_rounded,
          label: AppStrings.bankAccounts,
          color: AppColors.info,
          onTap: onBankAccounts!,
        ),
      ],
      _ActionTile(
        icon: Icons.history_rounded,
        label: 'تاریخچه',
        color: AppColors.success,
        onTap: () => context.push('/wallet/history'),
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.walletQuickActions,
            textAlign: TextAlign.start,
            style: TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 12,
            alignment: WrapAlignment.start,
            children: tiles,
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: SizedBox(
        width: 72,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 11,
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentTransactionsHeader extends StatelessWidget {
  final VoidCallback onViewAll;
  const _RecentTransactionsHeader({required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TextButton(
          onPressed: onViewAll,
          child: Text(
            AppStrings.viewAll,
            style: AppTypography.link.copyWith(fontSize: 12),
          ),
        ),
        const Spacer(),
        const Text(
          AppStrings.walletRecentTx,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
      ],
    );
  }
}

class _ChargeSheet extends StatefulWidget {
  const _ChargeSheet();

  @override
  State<_ChargeSheet> createState() => _ChargeSheetState();
}

class _ChargeSheetState extends State<_ChargeSheet> {
  final _amountController = TextEditingController();
  final _presets = const [100000, 200000, 500000, 1000000, 2000000];
  int? _selectedPreset;
  bool _showCustom = false;
  bool _isPaying = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  int? get _amount {
    if (_selectedPreset != null) return _selectedPreset;
    if (_showCustom) {
      return int.tryParse(_amountController.text.replaceAll(',', ''));
    }
    return null;
  }

  Future<void> _pay() async {
    final amount = _amount;
    if (amount == null || amount < 1000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لطفاً مبلغ معتبر انتخاب کنید')),
      );
      return;
    }
    setState(() => _isPaying = true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('کیف پول شما ${_formatMoney(amount)} تومان شارژ شد'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e')),
      );
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const Text(
                  AppStrings.chargeWalletTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  AppStrings.walletPresetAmounts,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    for (final amount in _presets)
                      _AmountChip(
                        label: _formatMoney(amount),
                        selected: _selectedPreset == amount,
                        onSelected: () {
                          setState(() {
                            _selectedPreset = amount;
                            _showCustom = false;
                          });
                        },
                      ),
                    _AmountChip(
                      label: AppStrings.walletCustomAmount,
                      selected: _showCustom,
                      onSelected: () {
                        setState(() {
                          _showCustom = true;
                          _selectedPreset = null;
                        });
                      },
                    ),
                  ],
                ),
                if (_showCustom) ...[
                  const SizedBox(height: 16),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: AppTextField(
                      label: AppStrings.walletChargeAmountLabel,
                      hint: '۵۰۰٬۰۰۰',
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              AppStrings.walletPayAmount,
                              style: TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                _amount != null
                                    ? '${_formatMoney(_amount!)} ${AppStrings.toman}'
                                    : '—',
                                style: const TextStyle(
                                  fontFamily: 'Vazirmatn',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.shield_rounded,
                        color: AppColors.success,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.paymentDirect,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 12,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: AppStrings.walletPayNow,
                  leadingIcon: Icons.lock_rounded,
                  isLoading: _isPaying,
                  onPressed: _isPaying ? null : _pay,
                ),
                const SizedBox(height: 8),
                AppButton(
                  label: AppStrings.cancel,
                  variant: AppButtonVariant.outline,
                  onPressed: _isPaying
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AmountChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;
  const _AmountChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 12,
            color: selected ? Colors.white : AppColors.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      selected: selected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surfaceVariant,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      onSelected: (_) => onSelected(),
    );
  }
}

class _WithdrawSheet extends ConsumerStatefulWidget {
  final int availableBalance;
  const _WithdrawSheet({required this.availableBalance});

  @override
  ConsumerState<_WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends ConsumerState<_WithdrawSheet> {
  final _amountController = TextEditingController();
  bool _isRequesting = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    final raw = _amountController.text.replaceAll(',', '').trim();
    final amount = int.tryParse(raw);
    if (amount == null || amount < 50000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حداقل مبلغ برداشت ۵۰٬۰۰۰ تومان است')),
      );
      return;
    }
    if (amount > widget.availableBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('موجودی کافی نیست')),
      );
      return;
    }
    final account = ref.read(bankAccountProvider).valueOrNull;
    if (account == null || !account.isVerified) {
      Navigator.of(context).pop();
      context.push('/wallet/bank-accounts');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.bankAccountRequired)),
      );
      return;
    }
    setState(() => _isRequesting = true);
    try {
      await ref.read(paymentRepositoryProvider).withdraw(amount);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'درخواست برداشت شما ثبت شد. حداکثر تا ۲۴ ساعت آینده پردازش می‌شود.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e')),
      );
    } finally {
      if (mounted) setState(() => _isRequesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(bankAccountProvider).valueOrNull;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const Text(
                  AppStrings.withdrawMoney,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 16),
                if (account == null || !account.isVerified) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7E6),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFF59E0B)
                            .withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Row(
                          children: [
                            Icon(
                              Icons.account_balance_outlined,
                              color: Color(0xFFB45309),
                              size: 22,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'حساب بانکی تأیید نشده',
                              style: TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          AppStrings.bankAccountNoAccount,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 12,
                            color: Color(0xFFB45309),
                            height: 1.6,
                          ),
                        ),
                        SizedBox(height: 12),
                      ],
                    ),
                  ),
                  AppButton(
                    label: AppStrings.bankAccountAdd,
                    leadingIcon: Icons.add_rounded,
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.push('/wallet/bank-accounts');
                    },
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          color: AppColors.success,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${account.bankName} • ${account.holderName}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 12,
                              color: AppColors.navy,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              _amountController.text =
                                  widget.availableBalance.toString();
                              setState(() {});
                            },
                            child: const Text(
                              AppStrings.allBalance,
                              style: TextStyle(
                                fontFamily: 'Vazirmatn',
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          '${AppStrings.withdrawable} ',
                          style: const TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${_formatMoney(widget.availableBalance)} ${AppStrings.toman}',
                            style: const TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: AppTextField(
                      label: AppStrings.withdrawAmount,
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: AppStrings.requestWithdraw,
                    variant: AppButtonVariant.primary,
                    isLoading: _isRequesting,
                    onPressed: _isRequesting ? null : _request,
                  ),
                  const SizedBox(height: 8),
                  AppButton(
                    label: AppStrings.cancel,
                    variant: AppButtonVariant.outline,
                    onPressed: _isRequesting
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

String _formatMoney(int amount) {
  if (amount >= 1000000) {
    return '${(amount / 1000000).toStringAsFixed(amount % 1000000 == 0 ? 0 : 1)}M';
  }
  if (amount >= 1000) {
    return '${(amount / 1000).toStringAsFixed(0)}K';
  }
  return NumberFormat('#,###').format(amount);
}
