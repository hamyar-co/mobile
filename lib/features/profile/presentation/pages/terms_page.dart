import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../l10n/strings.dart';

class TermsPage extends StatefulWidget {
  const TermsPage({super.key});

  @override
  State<TermsPage> createState() => _TermsPageState();
}

class _TermsPageState extends State<TermsPage> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const HamyarAppBar(
          title: AppStrings.termsOfService,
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
                      gradient: AppColors.gradientNavy,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.navy.withValues(alpha: 0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(
                          Icons.gavel_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                        SizedBox(height: 12),
                        Text(
                          AppStrings.termsOfService,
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
                          AppStrings.termsLastUpdated,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          AppStrings.termsRead,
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
                  _TermSection(
                    number: '۱',
                    title: 'پذیرش شرایط',
                    body:
                        'با استفاده از اپلیکیشن همیار، شما می‌پذیرید که این شرایط و ضوابط را به‌طور کامل مطالعه کرده‌اید و با آن‌ها موافق هستید. در صورت عدم موافقت با هر یک از این موارد، لطفاً از استفاده از سرویس خودداری فرمایید.',
                  ),
                  _TermSection(
                    number: '۲',
                    title: 'تعریف خدمات',
                    body:
                        'همیار یک بستر واسطه‌گری برای ارائه خدمات محلی در شهر ارومیه است. سفیران می‌توانند پیشنهاد قیمت خود را برای درخواست‌های مشتریان ارائه دهند و پس از تأیید، کار را انجام دهند.',
                  ),
                  _TermSection(
                    number: '۳',
                    title: 'ثبت‌نام و احراز هویت',
                    body:
                        'برای استفاده از خدمات، ثبت شماره موبایل و تأیید آن از طریق کد یکبار مصرف الزامی است. سفیران علاوه بر آن، باید مدارک هویتی و تصویر سلفی خود را برای بررسی ارائه دهند.',
                  ),
                  _TermSection(
                    number: '۴',
                    title: 'کیف پول و امانت',
                    body:
                        'موجودی کیف پول مشتری پس از انتخاب پیشنهاد به‌صورت امانت نزد سیستم نگهداری می‌شود و پس از تکمیل موفقیت‌آمیز کار به کیف پول سفیر منتقل می‌گردد. هرگونه آزادسازی یا برگشت مبلغ فقط از طریق واحد پشتیبانی امکان‌پذیر است.',
                  ),
                  _TermSection(
                    number: '۵',
                    title: 'لغو و عودت وجه',
                    body:
                        'در صورت لغو درخواست پیش از شروع کار، مبلغ امانت به‌طور کامل به کیف پول مشتری بازگردانده می‌شود. پس از شروع کار، شرایط لغو بر اساس توافق طرفین و با نظارت تیم پشتیبانی تعیین می‌گردد.',
                  ),
                  _TermSection(
                    number: '۶',
                    title: 'رفتار کاربران',
                    body:
                        'انتظار می‌رود تمامی کاربران (مشتری و سفیر) با احترام متقابل رفتار کنند. هرگونه توهین، تهدید، یا رفتار غیرحرفه‌ای منجر به تعلیق یا حذف حساب کاربری خواهد شد.',
                  ),
                  _TermSection(
                    number: '۷',
                    title: 'حریم خصوصی',
                    body:
                        'اطلاعات شخصی شما مطابق با سیاست حریم خصوصی همیار محافظت می‌شود. اطلاعات مکانی فقط در زمان ارائه خدمات استفاده خواهد شد و در اختیار شخص ثالث قرار نمی‌گیرد.',
                  ),
                  _TermSection(
                    number: '۸',
                    title: 'تغییرات در شرایط',
                    body:
                        'همیار حق تغییر این شرایط را در هر زمان برای خود محفوظ می‌داند. تغییرات از طریق همین صفحه اطلاع‌رسانی خواهد شد و ادامه استفاده از سرویس به منزله پذیرش تغییرات است.',
                  ),
                  _TermSection(
                    number: '۹',
                    title: 'تماس با ما',
                    body:
                        'در صورت هرگونه سوال یا ابهام درباره این شرایط، از طریق صفحه پشتیبانی با ما در ارتباط باشید.',
                    isLast: true,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            // ─── Bottom accept bar ───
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
                    InkWell(
                      onTap: () => setState(() => _accepted = !_accepted),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              height: 24,
                              width: 24,
                              child: Checkbox(
                                value: _accepted,
                                onChanged: (v) =>
                                    setState(() => _accepted = v ?? false),
                                activeColor: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                AppStrings.termsAccept,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontFamily: 'Vazirmatn',
                                  fontSize: 13,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'بستن',
                      onPressed: _accepted
                          ? () {
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              } else {
                                context.go('/home');
                              }
                            }
                          : null,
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

class _TermSection extends StatelessWidget {
  final String number;
  final String title;
  final String body;
  final bool isLast;

  const _TermSection({
    required this.number,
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
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      number,
                      style: const TextStyle(
                        fontFamily: 'Vazirmatn',
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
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
