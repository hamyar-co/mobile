import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/strings.dart';
import '../../domain/auth_state.dart';
import '../providers/auth_provider.dart';
import '../providers/otp_verification_provider.dart';
import '../widgets/otp_input.dart';

class OtpPage extends ConsumerStatefulWidget {
  final String phone;

  const OtpPage({
    required this.phone,
    super.key,
  });

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  final _otpController = TextEditingController();
  final _nameController = TextEditingController();
  Timer? _resendTimer;
  int _resendCountdown = 0;

  // 2 minutes (per spec) — was 60s.
  static const _resendSeconds = 120;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _nameController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendCountdown = _resendSeconds;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _resendCountdown--;
        if (_resendCountdown <= 0) {
          timer.cancel();
        }
      });
    });
  }

  bool _hasFullName(AuthStateAuthenticated auth) {
    final n = auth.user?.name;
    return n != null && n.trim().isNotEmpty;
  }

  Future<void> _handleVerifyOtp({required bool askForName}) async {
    if (_otpController.text.trim().isEmpty) {
      _showError('لطفاً کد تایید را وارد کنید');
      return;
    }
    final name = _nameController.text.trim();
    if (askForName && name.isEmpty) {
      _showError('لطفاً نام خود را وارد کنید');
      return;
    }

    try {
      await ref.read(otpVerificationProvider.notifier).verifyOtp(
            phone: widget.phone,
            otp: _otpController.text.trim(),
            name: askForName ? name : null,
          );

      if (mounted) {
        context.go('/home');
      }
    } catch (e) {
      final message = _getErrorMessage(e);
      if (mounted) _showError(message);
    }
  }

  Future<void> _handleResendOtp() async {
    if (_resendCountdown > 0) return;
    try {
      await ref.read(authNotifierProvider.notifier).sendOtp(widget.phone);
      _startResendTimer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('کد تایید دوباره ارسال شد'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      final message = _getErrorMessage(e);
      if (mounted) _showError(message);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  String _getErrorMessage(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'درخواست زمان‌بر شد. لطفاً دوباره تلاش کنید';
        case DioExceptionType.connectionError:
          return 'خطا در اتصال. لطفاً اتصال اینترنت خود را بررسی کنید';
        case DioExceptionType.badResponse:
          final err = error.response?.data?['error'];
          // Specific handling for the gateway's soft-timeout on /auth/verify-otp
          if (err is Map && err['code'] == 'VERIFY_TIMEOUT') {
            return err['message'] as String? ??
                'سرور در حال پردازش است. لطفاً چند ثانیه صبر کنید و دوباره تلاش کنید';
          }
          return err?['message'] as String? ?? 'خطایی ناشناخته رخ داد';
        default:
          return 'خطایی ناشناخته رخ داد. لطفاً دوباره تلاش کنید';
      }
    }
    if (error is TimeoutException) {
      return 'درخواست زمان‌بر شد. لطفاً دوباره تلاش کنید';
    }
    return error.toString();
  }

  @override
  Widget build(BuildContext context) {
    final otpState = ref.watch(otpVerificationProvider);
    final auth = ref.watch(authNotifierProvider).valueOrNull;
    // Show the name field only when the existing user record doesn't
    // already have a name. New users always see it.
    final showNameField =
        !(auth is AuthStateAuthenticated && _hasFullName(auth));
    final isLoading = otpState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.navy),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),

                // ─── Title ─────────────────────────────────────────────
                const Text(
                  'تایید شماره موبایل',
                  textAlign: TextAlign.start,
                  style: AppTypography.heading,
                ),
                const SizedBox(height: 8),
                Text(
                  'کد تایید برای ${widget.phone} ارسال شد',
                  textAlign: TextAlign.start,
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 32),

                // ─── Name field FIRST (only for new users) ─────────────
                if (showNameField) ...[
                  const Text(
                    'نام و نام خانوادگی',
                    textAlign: TextAlign.right,
                    style: AppTypography.title,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    textAlign: TextAlign.right,
                    keyboardType: TextInputType.name,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(60),
                    ],
                    decoration: InputDecoration(
                      hintText: 'مثال: علی رضایی',
                      hintTextDirection: TextDirection.rtl,
                      prefixIcon: const Icon(Icons.person_outline, size: 22),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: 24),
                ],

                // ─── OTP Input ─────────────────────────────────────────
                const Text(
                  'کد تایید',
                  textAlign: TextAlign.right,
                  style: AppTypography.title,
                ),
                const SizedBox(height: 12),
                OtpInput(
                  controller: _otpController,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 24),

                // ─── "Wrong number? Change" button ──────────────────────
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => context.go('/login'),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    label: const Text(
                      'شماره اشتباه است؟ تغییر شماره',
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ─── Error State ───────────────────────────────────────
                if (otpState.hasError)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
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
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                                fontFamily: 'Vazirmatn',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ─── Verify Button ─────────────────────────────────────
                AppButton(
                  label: 'تایید',
                  leadingIcon: Icons.arrow_back_rounded,
                  onPressed: isLoading
                      ? null
                      : () => _handleVerifyOtp(askForName: showNameField),
                  isLoading: isLoading,
                ),
                const SizedBox(height: 16),

                // ─── Resend Section (2 min countdown) ───────────────────
                Center(
                  child: _resendCountdown > 0
                      ? Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            'ارسال مجدد کد تا ${_formatCountdown(_resendCountdown)}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      : GestureDetector(
                          onTap: _handleResendOtp,
                          child: Text(
                            'ارسال مجدد کد',
                            style: AppTypography.link.copyWith(fontSize: 13),
                          ),
                        ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatCountdown(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
