import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class ServiceType {
  final IconData icon;
  final String label;
  const ServiceType({required this.icon, required this.label});
}

final serviceTypes = [
  const ServiceType(icon: Icons.shopping_bag_outlined, label: 'خرید و ارسال'),
  const ServiceType(icon: Icons.description_outlined, label: 'کارهای اداری'),
  const ServiceType(icon: Icons.local_shipping_outlined, label: 'حمل و جابجایی'),
  const ServiceType(icon: Icons.home_outlined, label: 'خدمات منزل'),
];

class ServiceTypeSelector extends StatelessWidget {
  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  const ServiceTypeSelector({
    super.key,
    this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(serviceTypes.length, (index) {
          final item = serviceTypes[index];
          final isSelected = selectedIndex == index;
          return GestureDetector(
            onTap: () => onSelected(index),
            child: Container(
              width: 100,
              margin: const EdgeInsetsDirectional.only(start: 8),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? Colors.transparent : AppColors.border,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.icon,
                    color: isSelected ? Colors.white : AppColors.navy,
                    size: 24,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.label,
                    style: AppTypography.caption.copyWith(
                      color: isSelected ? Colors.white : AppColors.navy,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
