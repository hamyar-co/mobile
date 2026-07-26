import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/strings.dart';

class BidCard extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final double rating;
  final int totalJobs;
  final int price;
  final bool isOnline;
  final VoidCallback onSelect;

  const BidCard({
    super.key,
    required this.name,
    this.avatarUrl,
    required this.rating,
    required this.totalJobs,
    required this.price,
    required this.isOnline,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          AppAvatar(
            size: 52,
            imageUrl: avatarUrl,
            showOnlineIndicator: isOnline,
            fallbackInitials: name.substring(0, 1),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(name, style: AppTypography.title),
                    const SizedBox(width: 6),
                    const Icon(Icons.star, color: AppColors.warning, size: 16),
                    const SizedBox(width: 2),
                    Text(rating.toString(), style: AppTypography.title),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalJobs ${AppStrings.bidTotalJobs}',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              Text(
                '${NumberFormat('#,###').format(price)} تومان',
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              AppButton(
                label: 'انتخاب',
                variant: AppButtonVariant.outline,
                width: 80,
                onPressed: onSelect,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
