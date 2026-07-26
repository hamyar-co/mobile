import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// First-login role chooser. Persists choice via AuthNotifier.switchRole
/// and routes the user to /home once selected.
class RoleSelectionPage extends ConsumerStatefulWidget {
  const RoleSelectionPage({super.key});

  @override
  ConsumerState<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends ConsumerState<RoleSelectionPage> {
  bool _isSubmitting = false;

  Future<void> _selectRole(UserRole role) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      await ref.read(authNotifierProvider.notifier).switchRole(role);
      if (!mounted) return;
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا در انتخاب نقش: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              const Center(
                child: Icon(
                  Icons.handshake_outlined,
                  size: 64,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.selectRole,
                textAlign: TextAlign.center,
                style: AppTypography.heading.copyWith(
                  color: AppColors.navy,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'برای شروع، نقش خود را انتخاب کنید. بعداً می‌توانید از پروفایل تغییر دهید.',
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 32),
              _RoleCard(
                title: AppStrings.customer,
                description: AppStrings.customerDesc,
                icon: Icons.shopping_bag_outlined,
                onTap: _isSubmitting ? null : () => _selectRole(UserRole.customer),
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
              _RoleCard(
                title: AppStrings.ambassador,
                description: AppStrings.ambassadorDesc,
                icon: Icons.delivery_dining_outlined,
                onTap: _isSubmitting
                    ? null
                    : () => _selectRole(UserRole.ambassador),
                color: AppColors.accent,
              ),
              const Spacer(),
              if (_isSubmitting)
                const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;

  const _RoleCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.title),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      textAlign: TextAlign.start,
                      style: AppTypography.caption.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_left, color: color, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}
