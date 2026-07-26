import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/strings.dart';
import '../../domain/user_model.dart';
import '../providers/auth_provider.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  UserRole? _selectedRole;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate() || _selectedRole == null) return;
    setState(() => _isLoading = true);

    try {
      await ref.read(authNotifierProvider.notifier).sendOtp(
            _phoneController.text.trim(),
          );
      if (mounted) {
        context.push('/otp', extra: _phoneController.text.trim());
      }
    } catch (e) {
      String message = AppStrings.unknownError;
      if (e is DioException) {
        switch (e.type) {
          case DioExceptionType.connectionTimeout:
          case DioExceptionType.sendTimeout:
          case DioExceptionType.receiveTimeout:
            message = AppStrings.timeoutError;
          case DioExceptionType.connectionError:
            message = AppStrings.connectionError;
          case DioExceptionType.badResponse:
            final err = e.response?.data?['error'];
            message = err?['message'] as String? ?? AppStrings.unknownError;
          default:
            message = AppStrings.unknownError;
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(AppStrings.register),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                AppTextField(
                  label: AppStrings.enterName,
                  hint: AppStrings.nameHint,
                  prefixIcon: Icons.person,
                  controller: _nameController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'نام خود را وارد کنید';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: AppTextField(
                    label: AppStrings.phoneNumber,
                    hint: AppStrings.phoneHint,
                    prefixIcon: Icons.phone_android,
                    keyboardType: TextInputType.phone,
                    controller: _phoneController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return AppStrings.invalidPhone;
                      }
                      if (value.trim().length < 10) {
                        return AppStrings.invalidPhone;
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  AppStrings.selectRole,
                  textAlign: TextAlign.center,
                  style: AppTypography.title,
                ),
                const SizedBox(height: 16),
                _RoleOptionCard(
                  title: AppStrings.customer,
                  description: AppStrings.customerDesc,
                  icon: Icons.person_outline,
                  isSelected: _selectedRole == UserRole.customer,
                  onTap: () =>
                      setState(() => _selectedRole = UserRole.customer),
                ),
                const SizedBox(height: 12),
                _RoleOptionCard(
                  title: AppStrings.ambassador,
                  description: AppStrings.ambassadorDesc,
                  icon: Icons.handyman_outlined,
                  isSelected: _selectedRole == UserRole.ambassador,
                  onTap: () =>
                      setState(() => _selectedRole = UserRole.ambassador),
                ),
                const SizedBox(height: 32),
                AppButton(
                  label: AppStrings.register,
                  onPressed: _register,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleOptionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.title.copyWith(
                      color: isSelected ? AppColors.primary : AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
