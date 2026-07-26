import 'package:flutter/material.dart';
import '../../features/auth/domain/user_model.dart';
import '../theme/app_colors.dart';

/// Modern, floating bottom navigation for Hamyar.
///
/// Design notes:
/// - Pill-shaped, rounded corners, soft shadow for depth
/// - Per-item "indicator" pill highlights the active item instead of a
///   generic bottom bar color change
/// - RTL-aware: visual order respects [Directionality] but the index passed
///   in is the same as before (0..N-1), so existing call-sites don't change
/// - Items differ for customer vs ambassador
class HamyarBottomNav extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onTap;
  final UserRole role;

  const HamyarBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    final items = role == UserRole.ambassador ? _safirItems : _customerItems;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: List.generate(items.length, (i) {
              final selected = i == currentIndex;
              return Expanded(
                child: _NavItemWidget(
                  item: items[i],
                  selected: selected,
                  onTap: () => onTap(i),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItemWidget extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavItemWidget({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : AppColors.textHint;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(32),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(
            selected ? item.activeIcon : item.icon,
            size: 22,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
  });
}

// Customer (مشتری): 5 items — home / requests / chat / wallet / profile
const _customerItems = <_NavItem>[
  _NavItem(
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
  ),
  _NavItem(
    icon: Icons.assignment_outlined,
    activeIcon: Icons.assignment_rounded,
  ),
  _NavItem(
    icon: Icons.chat_bubble_outline,
    activeIcon: Icons.chat_bubble_rounded,
  ),
  _NavItem(
    icon: Icons.account_balance_wallet_outlined,
    activeIcon: Icons.account_balance_wallet_rounded,
  ),
  _NavItem(
    icon: Icons.person_outline,
    activeIcon: Icons.person_rounded,
  ),
];

// Ambassador (سفیر): 4 items — home / orders / chat / profile
const _safirItems = <_NavItem>[
  _NavItem(
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
  ),
  _NavItem(
    icon: Icons.delivery_dining_outlined,
    activeIcon: Icons.delivery_dining,
  ),
  _NavItem(
    icon: Icons.chat_bubble_outline,
    activeIcon: Icons.chat_bubble_rounded,
  ),
  _NavItem(
    icon: Icons.person_outline,
    activeIcon: Icons.person_rounded,
  ),
];
