import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/auth_state.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/domain/user_model.dart';
import '../providers/bank_account_provider.dart';

/// Add a new bank account for ambassador withdrawals. The form
/// validates the holder name against the profile name and the IBAN
/// format, then locks the account once verified.
class AddBankAccountPage extends ConsumerStatefulWidget {
  const AddBankAccountPage({super.key});

  @override
  ConsumerState<AddBankAccountPage> createState() =>
      _AddBankAccountPageState();
}

class _AddBankAccountPageState extends ConsumerState<AddBankAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _holderController = TextEditingController();
  final _ibanController = TextEditingController();
  final _bankNameController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _holderController.dispose();
    _ibanController.dispose();
    _bankNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final auth = ref.read(authNotifierProvider).valueOrNull;
      if (auth is! AuthStateAuthenticated) {
        throw 'لطفاً ابتدا وارد شوید';
      }
      final user = auth.user;
      final profileName = (user?.name ?? '').trim();
      final profilePhone = (user?.phone ?? '').trim();
      if (profileName.isEmpty) {
        throw 'برای افزودن حساب بانکی ابتدا نام پروفایل خود را تکمیل کنید';
      }
      final account = await ref
          .read(bankAccountProvider.notifier)
          .addAccount(
            holderName: _holderController.text.trim(),
            iban: _ibanController.text.trim(),
            bankName: _bankNameController.text.trim(),
            profileName: profileName,
            profilePhone: profilePhone,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.bankAccountAddSuccess),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop(account);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is String ? e : 'خطا: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountAsync = ref.watch(bankAccountProvider);
    final account = accountAsync.valueOrNull;
    final isLocked = account?.isVerified == true;
    final auth = ref.watch(authNotifierProvider).valueOrNull;
    final isAmbassador = auth is AuthStateAuthenticated &&
        auth.activeRole == UserRole.ambassador;
    final user = auth is AuthStateAuthenticated ? auth.user : null;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: HamyarAppBar(
          title: AppStrings.bankAccountAdd,
          showBack: !isLocked,
        ),
        body: !isAmbassador
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 56,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.withdrawOnlyAmbassador,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 14,
                          color: AppColors.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        AppStrings.withdrawNotAllowed,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : isLocked
                ? _LockedView(account: account!)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              AppStrings.bankAccountAdd,
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              AppStrings.bankAccountPhoneMatch,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 12,
                                color: AppColors.navy,
                                height: 1.6,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              AppStrings.bankAccountMatchHint,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 11,
                                color: AppColors.textHint,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [AppColors.cardShadow],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppTextField(
                                label: AppStrings.bankAccountHolder,
                                hint: 'مثال: علی رضایی',
                                controller: _holderController,
                                prefixIcon: Icons.person_outline_rounded,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'نام صاحب حساب الزامی است';
                                  }
                                  final expected = (user?.name ?? '').trim();
                                  if (expected.isNotEmpty &&
                                      v.trim() != expected) {
                                    return 'نام باید با نام پروفایل شما یکسان باشد';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                label: AppStrings.bankAccountNumber,
                                hint: 'IR12 3456 7890 1234 5678 9012 34',
                                controller: _ibanController,
                                keyboardType: TextInputType.text,
                                prefixIcon: Icons.account_balance_rounded,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'شماره شبا الزامی است';
                                  }
                                  final cleaned =
                                      v.replaceAll(' ', '').toUpperCase();
                                  if (!RegExp(r'^IR[0-9]{24}$')
                                      .hasMatch(cleaned)) {
                                    return AppStrings.bankAccountIbanInvalid;
                                  }
                                  return null;
                                },
                                onChanged: (v) {
                                  // Auto-uppercase the prefix
                                  if (v.length >= 2) {
                                    final upper =
                                        v.substring(0, 2).toUpperCase();
                                    if (upper != v.substring(0, 2)) {
                                      _ibanController.value = TextEditingValue(
                                        text:
                                            upper + v.substring(2),
                                        selection: TextSelection.collapsed(
                                          offset: _ibanController.selection
                                                  .baseOffset +
                                              0,
                                        ),
                                      );
                                    }
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                label: AppStrings.bankAccountName,
                                hint: 'مثال: بانک ملی',
                                controller: _bankNameController,
                                prefixIcon: Icons.account_balance_outlined,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'نام بانک الزامی است';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF7E6),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  children: const [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      color: Color(0xFFB45309),
                                      size: 18,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        AppStrings.bankAccountLockedAfterVerify,
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          fontFamily: 'Vazirmatn',
                                          fontSize: 11,
                                          color: Color(0xFFB45309),
                                          height: 1.6,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              AppButton(
                                label: AppStrings.bankAccountVerify,
                                leadingIcon: Icons.verified_rounded,
                                isLoading: _isSubmitting,
                                onPressed: _isSubmitting ? null : _submit,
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

class _LockedView extends StatelessWidget {
  final dynamic account;
  const _LockedView({required this.account});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [AppColors.cardShadow],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: AppColors.success,
                        ),
                        SizedBox(width: 4),
                        Text(
                          AppStrings.bankAccountVerified,
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 11,
                            color: AppColors.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _LockedRow(
                icon: Icons.person_outline_rounded,
                label: AppStrings.bankAccountHolder,
                value: account.holderName as String,
              ),
              const SizedBox(height: 8),
              _LockedRow(
                icon: Icons.account_balance_rounded,
                label: AppStrings.bankAccountName,
                value: account.bankName as String,
              ),
              const SizedBox(height: 8),
              _LockedRow(
                icon: Icons.credit_card_rounded,
                label: AppStrings.bankAccountNumber,
                value: account.iban as String,
                ltr: true,
                canCopy: true,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.lock_rounded,
                      color: AppColors.textHint,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.bankAccountLocked,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LockedRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool ltr;
  final bool canCopy;

  const _LockedRow({
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
    this.canCopy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (canCopy)
          IconButton(
            icon: const Icon(
              Icons.copy_rounded,
              size: 16,
              color: AppColors.primary,
            ),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(AppStrings.txCopied)),
              );
            },
          ),
        Expanded(
          child: ltr
              ? Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 13,
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : Text(
                  value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 13,
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
        const SizedBox(width: 8),
        Text(
          '$label:',
          textAlign: TextAlign.right,
          style: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 12,
            color: AppColors.textHint,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 16),
        ),
      ],
    );
  }
}
