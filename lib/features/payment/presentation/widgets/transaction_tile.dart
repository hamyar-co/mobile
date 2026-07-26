import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/transaction_model.dart';

export '../../domain/transaction_model.dart' show TransactionType;

class TransactionTile extends StatelessWidget {
  final String description;
  final int amount;
  final String dateTime;
  final TransactionType type;
  final bool isPositive;

  const TransactionTile({
    super.key,
    required this.description,
    required this.amount,
    required this.dateTime,
    required this.type,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _iconColor().withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(_icon(), color: _iconColor(), size: 20),
      ),
      title: Text(description, style: AppTypography.body),
      subtitle: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(dateTime, style: AppTypography.caption),
      ),
      trailing: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          '${isPositive ? '+' : '-'}${NumberFormat('#,###').format(amount)} تومان',
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isPositive ? AppColors.success : AppColors.error,
          ),
        ),
      ),
    );
  }

  IconData _icon() {
    switch (type) {
      case TransactionType.deposit:
        return Icons.arrow_downward;
      case TransactionType.withdraw:
        return Icons.arrow_upward;
      case TransactionType.escrowHold:
        return Icons.lock_outline;
      case TransactionType.escrowRelease:
      case TransactionType.escrowReverse:
        return Icons.lock_open;
      case TransactionType.commission:
        return Icons.trending_down;
    }
  }

  Color _iconColor() {
    switch (type) {
      case TransactionType.deposit:
      case TransactionType.escrowRelease:
      case TransactionType.escrowReverse:
        return AppColors.success;
      case TransactionType.withdraw:
      case TransactionType.commission:
        return AppColors.error;
      case TransactionType.escrowHold:
        return AppColors.warning;
    }
  }
}
