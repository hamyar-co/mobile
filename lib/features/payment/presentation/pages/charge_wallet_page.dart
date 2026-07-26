import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/strings.dart';

class ChargeWalletPage extends StatelessWidget {
  const ChargeWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.chargeWalletTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.selectAmount,
              style: AppTypography.title,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [100000, 200000, 500000, 1000000, 2000000].map((amount) {
                return ChoiceChip(
                  label: Text(
                    '${NumberFormat('#,###').format(amount)} ${AppStrings.toman}',
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 13,
                    ),
                  ),
                  selected: false,
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  labelStyle: const TextStyle(color: AppColors.navy),
                  onSelected: (_) {},
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: AppStrings.chargeAmount,
              hint: 'مثال: ۵۰۰,۰۰۰',
              keyboardType: TextInputType.number,
              suffix: Text(
                AppStrings.toman,
                style: AppTypography.caption,
              ),
            ),
            const SizedBox(height: 32),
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
