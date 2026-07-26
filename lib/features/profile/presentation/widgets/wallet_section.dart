import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/strings.dart';
import '../../../payment/presentation/providers/payment_provider.dart';

/// Wallet section embedded in the profile page.
/// Shows balance and offers quick deposit/withdraw actions.
class WalletSection extends ConsumerWidget {
  const WalletSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAsync = ref.watch(walletProvider);
    final balance = walletAsync.valueOrNull?.balance ?? 0;
    final locked = walletAsync.valueOrNull?.lockedBalance ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined,
                  color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                AppStrings.wallet,
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          walletAsync.when(
            loading: () => const SizedBox(
              height: 28,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            error: (_, __) => Text(
              '—',
              style: AppTypography.heading.copyWith(color: Colors.white),
            ),
            data: (_) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${NumberFormat('#,###').format(balance.round())} ${AppStrings.toman}',
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          if (locked > 0) ...[
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${AppStrings.lockedBalance}: ${NumberFormat('#,###').format(locked.round())} ${AppStrings.toman}',
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _WalletActionButton(
                  label: AppStrings.chargeWallet,
                  icon: Icons.add_circle_outline,
                  onTap: () => context.push('/wallet/charge'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _WalletActionButton(
                  label: AppStrings.transactions,
                  icon: Icons.receipt_long_outlined,
                  onTap: () => context.push('/wallet'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WalletActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _WalletActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
