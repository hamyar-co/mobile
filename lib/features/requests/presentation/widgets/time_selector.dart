import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum TimeOption { urgent, today, scheduled }

class TimeSelector extends StatelessWidget {
  final TimeOption? selected;
  final ValueChanged<TimeOption> onSelected;

  const TimeSelector({
    super.key,
    this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _chip(
          icon: Icons.bolt,
          label: 'فوری',
          selected: selected == TimeOption.urgent,
          onTap: () => onSelected(TimeOption.urgent),
        ),
        const SizedBox(width: 8),
        _chip(
          icon: Icons.calendar_today,
          label: 'امروز',
          selected: selected == TimeOption.today,
          onTap: () => onSelected(TimeOption.today),
        ),
        const SizedBox(width: 8),
        _chip(
          icon: Icons.schedule,
          label: 'زمانبندی شده',
          selected: selected == TimeOption.scheduled,
          onTap: () => onSelected(TimeOption.scheduled),
        ),
      ],
    );
  }

  Widget _chip({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : AppColors.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
