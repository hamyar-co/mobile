import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum RequestStatus { inProgress, waiting, completed, cancelled }

class RequestStatusChip extends StatelessWidget {
  final RequestStatus status;

  const RequestStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _config(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config.bg,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        config.label,
        style: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: config.textColor,
        ),
      ),
    );
  }

  _ChipConfig _config(RequestStatus s) {
    switch (s) {
      case RequestStatus.inProgress:
        return _ChipConfig(
          bg: AppColors.primaryLight,
          textColor: AppColors.primary,
          label: 'در حال انجام',
        );
      case RequestStatus.waiting:
        return _ChipConfig(
          bg: const Color(0xFFFFF8E1),
          textColor: const Color(0xFFF59E0B),
          label: 'در انتظار همیار',
        );
      case RequestStatus.completed:
        return _ChipConfig(
          bg: AppColors.surfaceVariant,
          textColor: AppColors.textSecondary,
          label: 'تکمیل شده',
        );
      case RequestStatus.cancelled:
        return _ChipConfig(
          bg: const Color(0xFFFEE2E2),
          textColor: AppColors.error,
          label: 'لغو شده',
        );
    }
  }
}

class _ChipConfig {
  final Color bg;
  final Color textColor;
  final String label;
  const _ChipConfig({
    required this.bg,
    required this.textColor,
    required this.label,
  });
}
