import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/config/demo_mode_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static const _aboutUrl = 'http://hosseiw.ir';

  Future<void> _openAboutUrl(BuildContext context) async {
    final uri = Uri.parse(_aboutUrl);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('امکان باز کردن لینک وجود ندارد: $_aboutUrl')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDemo = ref.watch(demoModeProvider);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const HamyarAppBar(title: AppStrings.settings),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            const _SectionTitle(label: AppStrings.settingsAccount),
            _SettingsGroup(
              children: [
                _SettingsItem(
                  icon: Icons.person_outline_rounded,
                  iconColor: AppColors.primary,
                  label: AppStrings.personalInfo,
                  onTap: () => context.push('/profile/personal-info'),
                ),
                _SettingsItem(
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: AppColors.warning,
                  label: AppStrings.wallet,
                  onTap: () => context.push('/wallet'),
                ),
                _SettingsItem(
                  icon: Icons.science_outlined,
                  iconColor: const Color(0xFFB45309),
                  label: 'حالت دمو',
                  subtitle: isDemo
                      ? 'استفاده از داده‌های نمونه (بدون نیاز به سرور)'
                      : 'اتصال به ${AppConfig.baseUrl}',
                  trailing: Switch(
                    value: isDemo,
                    activeColor: AppColors.primary,
                    onChanged: (v) async {
                      await ref
                          .read(demoModeProvider.notifier)
                          .setDemoMode(v);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            v
                                ? 'حالت دمو فعال شد'
                                : 'حالت زنده فعال شد',
                          ),
                        ),
                      );
                    },
                  ),
                  isLast: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Support section — tickets are inside the support grouping
            // as the user requested.
            const _SectionTitle(label: AppStrings.settingsSupport),
            _SettingsGroup(
              children: [
                _SettingsItem(
                  icon: Icons.confirmation_number_outlined,
                  iconColor: AppColors.primary,
                  label: AppStrings.ticketList,
                  onTap: () => context.push('/support'),
                ),
                _SettingsItem(
                  icon: Icons.headset_mic_outlined,
                  iconColor: AppColors.info,
                  label: 'تماس و راهنما',
                  onTap: () => context.push('/profile/settings/support'),
                ),
                _SettingsItem(
                  icon: Icons.share_rounded,
                  iconColor: AppColors.success,
                  label: AppStrings.settingsShareApp,
                  onTap: () => _shareApp(context),
                ),
                _SettingsItem(
                  icon: Icons.star_rate_rounded,
                  iconColor: AppColors.warning,
                  label: AppStrings.settingsRateUs,
                  onTap: () => _rateApp(context),
                  isLast: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const _SectionTitle(label: AppStrings.settingsApp),
            _SettingsGroup(
              children: [
                _SettingsItem(
                  icon: Icons.notifications_outlined,
                  iconColor: AppColors.warning,
                  label: AppStrings.settingsNotifications,
                  onTap: () => _showInfo(context, 'به‌زودی'),
                ),
                _SettingsItem(
                  icon: Icons.privacy_tip_outlined,
                  iconColor: AppColors.success,
                  label: AppStrings.settingsPrivacy,
                  onTap: () => context.push('/profile/settings/privacy'),
                ),
                _SettingsItem(
                  icon: Icons.description_outlined,
                  iconColor: AppColors.info,
                  label: AppStrings.settingsTerms,
                  onTap: () => context.push('/profile/settings/terms'),
                ),
                _SettingsItem(
                  icon: Icons.info_outline_rounded,
                  iconColor: AppColors.textHint,
                  label: AppStrings.settingsAbout,
                  onTap: () => _openAboutUrl(context),
                  isLast: true,
                ),
              ],
            ),
            const SizedBox(height: 24),
            AppButton(
              label: AppStrings.settingsLogout,
              variant: AppButtonVariant.danger,
              leadingIcon: Icons.logout_rounded,
              onPressed: () => _confirmLogout(context, ref),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                '${AppStrings.settingsVersion} ۱.۰.۰',
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 12,
                  color: AppColors.textHint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _shareApp(BuildContext context) async {
    final uri = Uri(
      scheme: 'https',
      host: 'hamyar.ir',
      path: '/',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Future<void> _rateApp(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('به‌زودی در فروشگاه‌های اپ')),
    );
  }

  void _showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            AppStrings.logoutConfirm,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Vazirmatn'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                AppStrings.cancel,
                style: TextStyle(fontFamily: 'Vazirmatn'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                AppStrings.settingsLogout,
                style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await ref.read(authNotifierProvider.notifier).logout();
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;
  const _SectionTitle({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8, top: 4, bottom: 8),
      child: Text(
        label,
        textAlign: TextAlign.right,
        style: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              const Padding(
                padding: EdgeInsetsDirectional.only(start: 16),
                child: Divider(
                  height: 1,
                  color: AppColors.border,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isLast;

  const _SettingsItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 11,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.textHint,
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
