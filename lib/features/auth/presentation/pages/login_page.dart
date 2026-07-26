import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/strings.dart';
import '../providers/auth_provider.dart';
import '../providers/otp_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  // Local guard to prevent the button's onPressed from firing sendOtp
  // twice when the user double-taps or the form is somehow submitted
  // twice. The provider also has its own loading state, but this is
  // belt-and-braces — the previous bug produced 10 SMS in 2ms because
  // a fast double-tap could race past the AsyncValue.loading gate.
  bool _isSending = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final otpState = ref.watch(otpSendingProvider);

    Future<void> handleSendOtp() async {
      if (_isSending) return; // local re-entrancy guard
      if (!_formKey.currentState!.validate()) return;

      setState(() => _isSending = true);
      try {
        final phone = _toLatinDigits(_phoneController.text.trim());
        // The provider returns the dev-only OTP (null in prod/demo)
        // so we can show it inline when there's no real SMS provider.
        final devOtp =
            await ref.read(otpSendingProvider.notifier).sendOtp(phone);

        if (mounted) {
          if (devOtp != null && devOtp.isNotEmpty) {
            // Dev-mode: SMS provider is a placeholder, so the auth-service
            // hands us the code and we surface it where the developer
            // can't miss it. The banner uses LTR digits even though the
            // app is RTL — OTP codes are always Latin digits.
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: AppColors.primary,
                duration: const Duration(seconds: 12),
                content: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'کد تأیید (dev): $devOtp',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            );
          }
          context.push('/otp', extra: phone);
        }
      } catch (e) {
        String message = _getErrorMessage(e);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isSending = false);
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ─── Hero Section ────────────────────────────────────────────
              const _LoginHeroSection(),

              // ─── Form Card ─────────────────────────────────────────────
              Container(
                margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [AppColors.cardShadow],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'شماره موبایل',
                        textAlign: TextAlign.start,
                        style: AppTypography.title,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        textAlign: TextAlign.start,
                        textDirection: TextDirection.rtl,
                        keyboardType: TextInputType.number,
                        // Accept Persian/Arabic-Indic digits visually but
                        // normalize to Latin digits in the controller
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                          _PersianToLatinDigitFormatter(),
                        ],
                        validator: (value) {
                          final digits = _toLatinDigits(value?.trim() ?? '');
                          if (digits.isEmpty) {
                            return 'شماره موبایل را وارد کنید';
                          }
                          // Iranian mobile: 11 digits, starts with 09
                          final phoneReg = RegExp(r'^09[0-9]{9}$');
                          if (!phoneReg.hasMatch(digits)) {
                            return 'شماره موبایل معتبر نیست (مثال: ۰۹۱۲۳۴۵۶۷۸۹)';
                          }
                          return null;
                        },
                        decoration: const InputDecoration(
                          hintText: '۰۹۱۲۳۴۵۶۷۸۹',
                          hintTextDirection: TextDirection.rtl,
                          prefixIcon: Icon(Icons.phone_outlined, size: 22),
                          counterText: '',
                        ),
                        style: AppTypography.body,
                      ),
                      const SizedBox(height: 24),
                      // Show error state if OTP sending failed
                      if (otpState.hasError)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.red.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _getErrorMessage(otpState.error),
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      AppButton(
                        label: AppStrings.sendOtp,
                        leadingIcon: Icons.arrow_back_rounded,
                        onPressed: (otpState.isLoading || _isSending)
                            ? null
                            : handleSendOtp,
                        isLoading: otpState.isLoading || _isSending,
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Trust Section ──────────────────────────────────────────
              const _TrustSection(),

              const SizedBox(height: 32),

              // ─── Footer ─────────────────────────────────────────────────
              const _LoginFooter(),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _getErrorMessage(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return AppStrings.timeoutError;
        case DioExceptionType.connectionError:
          return AppStrings.connectionError;
        case DioExceptionType.badResponse:
          final err = error.response?.data?['error'];
          return err?['message'] as String? ?? AppStrings.unknownError;
        default:
          return AppStrings.unknownError;
      }
    }
    return error.toString();
  }
}

/// Hero section with branding and welcome message
class _LoginHeroSection extends StatelessWidget {
  const _LoginHeroSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -40,
            left: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            right: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.phone_android_outlined,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'به همیار خوش آمدی',
                          style: AppTypography.heading,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'برای شروع شماره موبایلت رو وارد کن',
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Trust features section
class _TrustSection extends StatelessWidget {
  const _TrustSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _trustItem(Icons.lock_outline, 'امنیت بالا'),
          _trustItem(Icons.flash_on_outlined, 'سرعت بالا'),
          _trustItem(Icons.support_agent_outlined, 'پشتیبانی ۲۴/۷'),
        ],
      ),
    );
  }

  Widget _trustItem(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.navy,
          ),
        ),
      ],
    );
  }
}

/// Footer with terms and privacy links
class _LoginFooter extends StatelessWidget {
  const _LoginFooter();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {},
              child: Text(
                AppStrings.privacyPolicy,
                style: AppTypography.link.copyWith(fontSize: 11),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                '•',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: Text(
                AppStrings.termsOfService,
                style: AppTypography.link.copyWith(fontSize: 11),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'با ورود به همیار، شرایط استفاده و قوانین حریم خصوصی را می‌پذیری',
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(fontSize: 10),
        ),
      ],
    );
  }
}

// ─── Helpers ─────────────────────────────────────────────────────────────

/// Convert Persian/Arabic-Indic digits to Latin (0-9).
String _toLatinDigits(String input) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final buf = StringBuffer();
  for (final ch in input.runes) {
    final p = persian.indexOf(String.fromCharCode(ch));
    if (p >= 0) {
      buf.write(p);
      continue;
    }
    final a = arabic.indexOf(String.fromCharCode(ch));
    if (a >= 0) {
      buf.write(a);
      continue;
    }
    buf.writeCharCode(ch);
  }
  return buf.toString();
}

/// Input formatter that accepts Persian/Arabic digits but stores them as
/// Latin (so the backend gets the format it expects). Allows the user to
/// paste/type a number in any common digit script.
class _PersianToLatinDigitFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final converted = _toLatinDigits(newValue.text);
    return TextEditingValue(
      text: converted,
      selection: converted.length == newValue.text.length
          ? newValue.selection
          : TextSelection.collapsed(offset: converted.length),
    );
  }
}
