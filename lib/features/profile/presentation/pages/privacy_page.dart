import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../l10n/strings.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const HamyarAppBar(
          title: AppStrings.privacyPolicy,
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  // ─── Hero card ───
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientGreen,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(
                          Icons.shield_outlined,
                          color: Colors.white,
                          size: 36,
                        ),
                        SizedBox(height: 12),
                        Text(
                          AppStrings.privacyPolicy,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          AppStrings.privacyLastUpdated,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          AppStrings.privacyIntro,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            color: Colors.white,
                            fontSize: 13,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ─── Sections ───
                  _PrivacySection(
                    icon: Icons.fingerprint_rounded,
                    title: AppStrings.privacyDataTitle,
                    body: AppStrings.privacyDataBody,
                  ),
                  _PrivacySection(
                    icon: Icons.manage_search_rounded,
                    title: AppStrings.privacyUsageTitle,
                    body: AppStrings.privacyUsageBody,
                  ),
                  _PrivacySection(
                    icon: Icons.share_rounded,
                    title: AppStrings.privacySharingTitle,
                    body: AppStrings.privacySharingBody,
                  ),
                  _PrivacySection(
                    icon: Icons.lock_rounded,
                    title: AppStrings.privacySecurityTitle,
                    body: AppStrings.privacySecurityBody,
                  ),
                  _PrivacySection(
                    icon: Icons.history_toggle_off_rounded,
                    title: AppStrings.privacyRetentionTitle,
                    body: AppStrings.privacyRetentionBody,
                  ),
                  _PrivacySection(
                    icon: Icons.gavel_rounded,
                    title: AppStrings.privacyRightsTitle,
                    body: AppStrings.privacyRightsBody,
                  ),
                  _PrivacySection(
                    icon: Icons.contact_support_rounded,
                    title: AppStrings.privacyContactTitle,
                    body: AppStrings.privacyContactBody,
                    isLast: true,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            // ─── Bottom CTA ───
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 12,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'پشتیبانی همیار',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 12,
                              color: AppColors.textHint,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.support_agent_rounded,
                          color: AppColors.primary,
                          size: 18,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'بستن',
                      onPressed: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          context.go('/home');
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacySection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final bool isLast;

  const _PrivacySection({
    required this.icon,
    required this.title,
    required this.body,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Text(
              body,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
