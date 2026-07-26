import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/auth_state.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/profile_model.dart';
import '../providers/profile_provider.dart';

class PersonalInfoPage extends ConsumerStatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  ConsumerState<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends ConsumerState<PersonalInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String? _avatarPath;
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _initFromProfile(ProfileModel? p) {
    if (_initialized || p == null) return;
    _nameController.text = p.name ?? '';
    _emailController.text = p.email ?? '';
    _initialized = true;
  }

  Future<void> _pickAvatar() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
      );
      if (file != null) {
        setState(() => _avatarPath = file.path);
      }
    } catch (e) {
      if (!mounted) return;
      _toast('خطا در انتخاب تصویر: $e', isError: true);
    }
  }

  Future<void> _save(ProfileModel current) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      if (_avatarPath != null && !_avatarPath!.startsWith('http') &&
          !_avatarPath!.startsWith('data:')) {
        await ref.read(profileProvider.notifier).uploadAvatar(_avatarPath!);
      }
      await ref.read(profileProvider.notifier).updateProfile({
        'name': _nameController.text.trim(),
        if (_emailController.text.trim().isNotEmpty)
          'email': _emailController.text.trim(),
      });
      if (!mounted) return;
      _toast('اطلاعات با موفقیت ذخیره شد');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      _toast('خطا در ذخیره اطلاعات: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _toast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final auth = ref.watch(authNotifierProvider);
    final authUser = auth.valueOrNull is AuthStateAuthenticated
        ? (auth.valueOrNull as AuthStateAuthenticated).user
        : null;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const HamyarAppBar(title: AppStrings.personalInfo),
        body: profileAsync.when(
          loading: () => const Center(child: ShimmerLoading()),
          error: (e, _) {
            if (authUser != null && !_initialized) {
              _nameController.text = authUser.name ?? '';
              _emailController.text = '';
              _initialized = true;
            }
            return _buildForm(
              profile: ProfileModel(
                id: authUser?.id ?? '',
                phone: authUser?.phone ?? '',
                name: authUser?.name,
                email: null,
                avatarUrl: authUser?.avatarUrl,
                isAmbassadorApproved: authUser?.isAmbassadorApproved ?? false,
                rating: authUser?.rating ?? 0,
                totalJobs: authUser?.totalJobs ?? 0,
                createdAt: DateTime.now(),
              ),
              showRetry: true,
              errorMessage: '$e',
            );
          },
          data: (profile) {
            if (profile == null) {
              if (authUser != null && !_initialized) {
                _nameController.text = authUser.name ?? '';
                _emailController.text = '';
                _initialized = true;
              }
              return _buildForm(
                profile: ProfileModel(
                  id: authUser?.id ?? '',
                  phone: authUser?.phone ?? '',
                  name: authUser?.name,
                  email: null,
                  avatarUrl: authUser?.avatarUrl,
                  isAmbassadorApproved: authUser?.isAmbassadorApproved ?? false,
                  rating: authUser?.rating ?? 0,
                  totalJobs: authUser?.totalJobs ?? 0,
                  createdAt: DateTime.now(),
                ),
              );
            }
            _initFromProfile(profile);
            return _buildForm(profile: profile);
          },
        ),
      ),
    );
  }

  Widget _buildForm({
    required ProfileModel profile,
    bool showRetry = false,
    String? errorMessage,
  }) {
    return Column(
      children: [
        if (showRetry)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: AppColors.error,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'خطا در بارگذاری اطلاعات — از اطلاعات ذخیره‌شده استفاده می‌شود',
                      textAlign: TextAlign.right,
                      style: AppTypography.caption,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(profileProvider.notifier).refresh(),
                    child: const Text(
                      'تلاش دوباره',
                      style: TextStyle(fontFamily: 'Vazirmatn'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ─── Avatar ───────────────────────────────
                  Center(
                    child: GestureDetector(
                      onTap: _pickAvatar,
                      child: Stack(
                        children: [
                          _avatarPath != null &&
                                  !_avatarPath!.startsWith('http') &&
                                  !_avatarPath!.startsWith('data:')
                              ? ClipOval(
                                  child: Image.file(
                                    File(_avatarPath!),
                                    width: 96,
                                    height: 96,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : AppAvatar(
                                  size: 96,
                                  imageUrl: profile.avatarUrl,
                                  fallbackInitials:
                                      profile.name?.isNotEmpty == true
                                          ? profile.name!.substring(0, 1)
                                          : 'ک',
                                  borderColor: AppColors.primary,
                                  borderWidth: 2,
                                ),
                          PositionedDirectional(
                            bottom: 0,
                            end: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'برای تغییر عکس، روی آن ضربه بزنید',
                    textAlign: TextAlign.center,
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: 24),

                  // ─── Phone (read-only) ─────────────────────
                  AppTextField(
                    label: AppStrings.phoneNumber,
                    controller:
                        TextEditingController(text: profile.phone),
                    enabled: false,
                    keyboardType: TextInputType.phone,
                    prefixIcon: Icons.phone_outlined,
                  ),
                  const SizedBox(height: 16),

                  // ─── Name (editable) ───────────────────────
                  AppTextField(
                    label: 'نام و نام خانوادگی',
                    hint: 'نام خود را وارد کنید',
                    controller: _nameController,
                    prefixIcon: Icons.person_outline,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'نام الزامی است';
                      }
                      if (v.trim().length < 2) {
                        return 'نام باید حداقل ۲ کاراکتر باشد';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // ─── Email (editable, optional) ───────────
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: AppTextField(
                      label: 'ایمیل (اختیاری)',
                      hint: 'example@email.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email_outlined,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        final emailRegex = RegExp(
                          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                        );
                        if (!emailRegex.hasMatch(v.trim())) {
                          return 'ایمیل معتبر نیست';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            top: false,
            child: AppButton(
              label: AppStrings.save,
              isLoading: _isSaving,
              onPressed: _isSaving ? null : () => _save(profile),
            ),
          ),
        ),
      ],
    );
  }
}
