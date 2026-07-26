import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/strings.dart';

class PaymentPage extends StatelessWidget {
  const PaymentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.paymentMethod),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('۱۵۰,۰۰۰', style: AppTypography.amount.copyWith(color: AppColors.navy)),
                        Text(AppStrings.toman, style: AppTypography.caption),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'مبلغ قابل پرداخت:',
                    style: AppTypography.title,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: AppColors.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(AppStrings.paymentDirect, style: AppTypography.body),
                        Text('پرداخت امن به درگاه زرین‌پال', style: AppTypography.caption),
                      ],
                    ),
                  ),
                  Icon(Icons.account_balance, color: AppColors.primary, size: 24),
                ],
              ),
            ),
            const Spacer(),
            AppButton(
              label: AppStrings.confirmAndPay,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
