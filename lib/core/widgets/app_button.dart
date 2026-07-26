import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum AppButtonVariant { primary, outline, danger, ghost }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final IconData? leadingIcon;
  final double? width;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.leadingIcon,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = width ?? double.infinity;
    final disabled = onPressed == null || isLoading;

    switch (variant) {
      case AppButtonVariant.primary:
        return _buildPrimary(disabled, effectiveWidth);
      case AppButtonVariant.outline:
        return _buildOutline(disabled, effectiveWidth);
      case AppButtonVariant.danger:
        return _buildDanger(disabled, effectiveWidth);
      case AppButtonVariant.ghost:
        return _buildGhost(disabled, effectiveWidth);
    }
  }

  Widget _buildPrimary(bool disabled, double w) {
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: SizedBox(
        width: w,
        height: 56,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: _buildContent(Colors.white),
        ),
      ),
    );
  }

  Widget _buildOutline(bool disabled, double w) {
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: SizedBox(
        width: w,
        height: 56,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: _buildContent(AppColors.primary),
        ),
      ),
    );
  }

  Widget _buildDanger(bool disabled, double w) {
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: SizedBox(
        width: w,
        height: 56,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.error),
            foregroundColor: AppColors.error,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: _buildContent(AppColors.error),
        ),
      ),
    );
  }

  Widget _buildGhost(bool disabled, double w) {
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: SizedBox(
        width: w,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
          ),
          child: _buildContent(AppColors.primary),
        ),
      ),
    );
  }

  Widget _buildContent(Color textColor) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: textColor,
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: variant == AppButtonVariant.primary ? 16 : 15,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        if (leadingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(leadingIcon, size: 20, color: textColor),
        ],
      ],
    );
  }
}
