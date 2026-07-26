import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import 'request_status_chip.dart';

class RequestCard extends StatelessWidget {
  final String serviceType;
  final RequestStatus status;
  final String address;
  final String time;
  final int? price;

  const RequestCard({
    super.key,
    required this.serviceType,
    required this.status,
    required this.address,
    required this.time,
    this.price,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(serviceType, style: AppTypography.title),
              const SizedBox(width: 8),
              RequestStatusChip(status: status),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, size: 14, color: AppColors.primary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  address,
                  style: AppTypography.caption,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.access_time, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  time,
                  style: AppTypography.caption,
                ),
              ),
            ],
          ),
          if (price != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${NumberFormat('#,###').format(price)} تومان',
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
