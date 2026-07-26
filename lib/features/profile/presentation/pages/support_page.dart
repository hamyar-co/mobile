import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/strings.dart';

/// Support page: live chat (opens URL), phone (callable), email (mailto),
/// and a contact form for in-app messages.
class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('امکان باز کردن لینک وجود ندارد: $url')),
      );
    }
  }

  Future<void> _openEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@hamyar.ir',
      query: 'subject=پشتیبانی همیار',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('برنامه ایمیل یافت نشد')),
      );
    }
  }

  Future<void> _callNumber(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('امکان برقراری تماس وجود ندارد')),
      );
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    // Simulate send. Real implementation would POST to /support endpoint.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    _nameController.clear();
    _subjectController.clear();
    _messageController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('پیام شما با موفقیت ارسال شد')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.support),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.navy,
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Live chat card ────────────────────────────────────
            _ContactCard(
              icon: Icons.chat_bubble_outline,
              iconColor: AppColors.primary,
              title: 'گفتگوی زنده',
              subtitle: 'برای دریافت پشتیبانی آنلاین کلیک کنید',
              actionLabel: 'شروع گفتگو',
              onAction: () => _openUrl('http://hosseiw.ir'),
            ),
            const SizedBox(height: 12),

            // ─── Phone numbers ─────────────────────────────────────
            _ContactCard(
              icon: Icons.phone_outlined,
              iconColor: AppColors.success,
              title: 'تماس تلفنی',
              subtitle: '۰۴۴-۳۳۴۴۵۵۶۶  •  ۰۹۱۴۰۰۰۰۰۰۰',
              actionLabel: 'تماس',
              onAction: () => _callNumber('04433445566'),
              isLtrSubtitle: true,
            ),
            const SizedBox(height: 12),

            // ─── Email ─────────────────────────────────────────────
            _ContactCard(
              icon: Icons.email_outlined,
              iconColor: AppColors.info,
              title: 'ایمیل',
              subtitle: 'support@hamyar.ir',
              actionLabel: 'ارسال ایمیل',
              onAction: _openEmail,
              isLtrSubtitle: true,
            ),
            const SizedBox(height: 24),

            // ─── Contact form ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ارسال پیام',
                      style: AppTypography.title.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'پیام شما مستقیماً به تیم پشتیبانی ارسال می‌شود',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'نام و نام خانوادگی',
                      controller: _nameController,
                      prefixIcon: Icons.person_outline,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'نام الزامی است';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'موضوع',
                      controller: _subjectController,
                      prefixIcon: Icons.subject_outlined,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'موضوع الزامی است';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'پیام',
                      hint: 'پیام خود را بنویسید...',
                      controller: _messageController,
                      maxLines: 5,
                      maxLength: 500,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'پیام الزامی است';
                        }
                        if (v.trim().length < 10) {
                          return 'پیام باید حداقل ۱۰ کاراکتر باشد';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      label: 'ارسال پیام',
                      leadingIcon: Icons.send_outlined,
                      isLoading: _isSubmitting,
                      onPressed: _isSubmitting ? null : _submitForm,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;
  final bool isLtrSubtitle;

  const _ContactCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
    this.isLtrSubtitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.title.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  textAlign: TextAlign.start,
                  style: AppTypography.caption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppButton(
            label: actionLabel,
            variant: AppButtonVariant.outline,
            width: null,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}
