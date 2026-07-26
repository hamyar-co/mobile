import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class TrustBadgeRow extends StatelessWidget {
  const TrustBadgeRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _TrustBadge(
          icon: Icons.bolt,
          label: 'سریع و آسان',
          caption: 'در کمترین زمان ممکن',
        ),
        _TrustBadge(
          icon: Icons.shield,
          label: 'ایمن و مطمئن',
          caption: 'پرداخت امن و حفاظت از اطلاعات',
        ),
        _TrustBadge(
          icon: Icons.headset_mic,
          label: 'پشتیبانی ۲۴/۷',
          caption: 'همیشه در کنار شما',
        ),
      ],
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String caption;

  const _TrustBadge({
    required this.icon,
    required this.label,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppColors.primary, size: 24),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        Text(
          caption,
          style: AppTypography.caption,
        ),
      ],
    );
  }
}
