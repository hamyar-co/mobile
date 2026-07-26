import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// App-wide AppBar that follows the Persian RTL convention where the
/// title sits in the middle, the back/leading control sits on the
/// **left** edge of the bar (so it mirrors the user's leftward reading
/// flow), and the action area sits on the right. This is the inverse
/// of the default Flutter RTL behavior (which puts `leading` on the
/// right). The user requested this "reversed" layout explicitly.
class HamyarAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  final VoidCallback? onBack;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool centerTitle;
  final Widget? leading;
  final PreferredSizeWidget? bottom;

  const HamyarAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showBack = true,
    this.onBack,
    this.backgroundColor = Colors.white,
    this.foregroundColor = AppColors.navy,
    this.centerTitle = true,
    this.leading,
    this.bottom,
  });

  @override
  Size get preferredSize {
    final base = 56.0;
    final bottomHeight = bottom?.preferredSize.height ?? 0;
    return Size.fromHeight(base + bottomHeight);
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: centerTitle,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      title: subtitle == null
          ? Text(
              title,
              style: AppTypography.title.copyWith(
                color: foregroundColor,
                fontSize: 16,
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTypography.title.copyWith(
                    color: foregroundColor,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: AppTypography.caption.copyWith(
                    color: foregroundColor.withValues(alpha: 0.7),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
      leading: leading ??
          (showBack
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, size: 22),
                  onPressed: onBack ?? () => context.canPop() ? context.pop() : null,
                )
              : const SizedBox.shrink()),
      actions: actions,
      bottom: bottom,
    );
  }
}
