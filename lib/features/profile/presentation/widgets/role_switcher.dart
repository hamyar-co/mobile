import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/auth_state.dart';
import '../../../auth/domain/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Inline role switcher shown on the profile page.
///
/// Behavior:
/// - Renders nothing if user is unauthenticated
/// - Renders nothing if the user has only one role (no point showing a switcher)
/// - On tap of the inactive role: calls AuthNotifier.switchRole, which POSTs
///   to /auth/switch-role on the gateway, updates the JWT, reconnects the
///   socket, and updates the active role in the auth state
/// - Shows a small loading spinner during the switch so taps don't get queued
class RoleSwitcher extends ConsumerStatefulWidget {
  const RoleSwitcher({super.key});

  @override
  ConsumerState<RoleSwitcher> createState() => _RoleSwitcherState();
}

class _RoleSwitcherState extends ConsumerState<RoleSwitcher> {
  UserRole? _switchingTo;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authNotifierProvider);
    final state = auth.valueOrNull;
    if (state is! AuthStateAuthenticated) return const SizedBox.shrink();

    final active = state.activeRole;
    final roles = state.roles;
    final canSwitch = roles.length > 1;

    if (!canSwitch) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              const Icon(
                Icons.swap_horiz_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                AppStrings.switchRole,
                style: AppTypography.title.copyWith(
                  color: AppColors.primary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _RoleChip(
                  label: AppStrings.customer,
                  icon: Icons.shopping_bag_outlined,
                  activeIcon: Icons.shopping_bag_rounded,
                  isActive: active == UserRole.customer,
                  isLoading: _switchingTo == UserRole.customer,
                  onTap: active == UserRole.customer || _switchingTo != null
                      ? null
                      : () => _switchRole(UserRole.customer),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RoleChip(
                  label: AppStrings.ambassador,
                  icon: Icons.delivery_dining_outlined,
                  activeIcon: Icons.delivery_dining_rounded,
                  isActive: active == UserRole.ambassador,
                  isLoading: _switchingTo == UserRole.ambassador,
                  onTap: active == UserRole.ambassador || _switchingTo != null
                      ? null
                      : () => _switchRole(UserRole.ambassador),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _switchRole(UserRole role) async {
    setState(() => _switchingTo = role);
    try {
      await ref.read(authNotifierProvider.notifier).switchRole(role);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            role == UserRole.ambassador
                ? 'به نقش سفیر تغییر کردید'
                : 'به نقش مشتری تغییر کردید',
          ),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      // Refresh profile (so role-aware widgets update) and navigate home
      // ignore: unused_result
      ref.invalidate(authNotifierProvider);
      if (mounted) context.go('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا در تغییر نقش: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) setState(() => _switchingTo = null);
    }
  }
}

class _RoleChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isActive;
  final bool isLoading;
  final VoidCallback? onTap;

  const _RoleChip({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isActive ? AppColors.primary : Colors.white;
    final fg = isActive ? Colors.white : AppColors.primary;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(fg),
                  ),
                )
              else
                Icon(isActive ? activeIcon : icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
