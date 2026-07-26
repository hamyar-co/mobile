import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/strings.dart';
import '../../data/requests_repository.dart';
import '../providers/requests_provider.dart';
import '../widgets/service_type_selector.dart';
import '../widgets/time_selector.dart';

/// Create-request page — minimal, multi-section form with a sticky submit
/// button. Sections:
///   1. Service type (required)
///   2. Description (required, ≥10 chars)
///   3. Origin location (required)
///   4. Time (now / scheduled)
///   5. Budget (optional)
///
/// On submit: POST /requests. In demo mode, simulates success and refreshes
/// the requests list so the home page picks it up.
class CreateRequestPage extends ConsumerStatefulWidget {
  const CreateRequestPage({super.key});

  @override
  ConsumerState<CreateRequestPage> createState() => _CreateRequestPageState();
}

class _CreateRequestPageState extends ConsumerState<CreateRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _budgetController = TextEditingController();
  int? _selectedServiceIndex;
  TimeOption? _selectedTime;
  String? _originAddress;
  String? _destAddress;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedServiceIndex == null) {
      _toast('لطفاً نوع درخواست را انتخاب کنید', isError: true);
      return;
    }
    if (_originAddress == null || _originAddress!.isEmpty) {
      _toast('لطفاً مبدأ را از روی نقشه انتخاب کنید', isError: true);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final serviceTypes = ['خرید و ارسال', 'کارهای اداری', 'حمل و نقل', 'تعمیرات', 'خدمات منزل', 'سایر'];
      final budget = int.tryParse(
        _budgetController.text.replaceAll(',', '').replaceAll(' ', ''),
      );
      final payload = <String, dynamic>{
        'title': serviceTypes[_selectedServiceIndex!],
        'description': _descriptionController.text.trim(),
        'originAddress': _originAddress,
        if (_destAddress != null) 'destinationAddress': _destAddress,
        if (budget != null) 'budgetMin': budget,
        'status': 'open',
      };
      final repository = ref.read(requestsRepositoryProvider);
      await repository.createRequest(payload);

      // Refresh the list so the home page shows the new request
      // ignore: unused_result
      ref.invalidate(requestsListProvider);

      if (!mounted) return;
      _toast('درخواست شما با موفقیت ثبت شد');
      // Go back to home to see it in the list
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      _toast('خطا در ثبت درخواست: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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

  String? _validateDescription(String? v) {
    if (v == null || v.trim().isEmpty) return 'توضیحات درخواست الزامی است';
    if (v.trim().length < 10) return 'توضیحات باید حداقل ۱۰ کاراکتر باشد';
    return null;
  }

  String? _validateBudget(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final cleaned = v.replaceAll(',', '').replaceAll(' ', '');
    final parsed = int.tryParse(cleaned);
    if (parsed == null) return 'مبلغ باید عدد باشد';
    if (parsed <= 0) return 'مبلغ باید بزرگ‌تر از صفر باشد';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          AppStrings.newRequest,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel('نوع خدمت', required: true),
                    ServiceTypeSelector(
                      selectedIndex: _selectedServiceIndex,
                      onSelected: (i) =>
                          setState(() => _selectedServiceIndex = i),
                    ),
                    const SizedBox(height: 24),
                    _SectionLabel('توضیحات', required: true),
                    AppTextField(
                      hint: 'جزئیات درخواستت رو بنویس...',
                      maxLines: 4,
                      maxLength: 1000,
                      controller: _descriptionController,
                      validator: _validateDescription,
                    ),
                    const SizedBox(height: 16),
                    _SectionLabel('موقعیت مکانی', required: true),
                    _LocationButton(
                      label: 'مبدأ',
                      address: _originAddress,
                      onTap: () async {
                        final result = await context.push<String>(
                          '/requests/map-picker',
                        );
                        if (result != null) {
                          setState(() => _originAddress = result);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    _LocationButton(
                      label: 'مقصد (اختیاری)',
                      address: _destAddress,
                      isOptional: true,
                      onTap: () async {
                        final result = await context.push<String>(
                          '/requests/map-picker',
                        );
                        if (result != null) {
                          setState(() => _destAddress = result);
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    _SectionLabel('زمان انجام'),
                    TimeSelector(
                      selected: _selectedTime,
                      onSelected: (t) => setState(() => _selectedTime = t),
                    ),
                    const SizedBox(height: 24),
                    _SectionLabel('بودجه پیشنهادی (اختیاری)'),
                    AppTextField(
                      hint: 'مثال: ۱۵۰,۰۰۰',
                      keyboardType: TextInputType.number,
                      controller: _budgetController,
                      validator: _validateBudget,
                      suffix: Text(
                        'تومان',
                        style: AppTypography.caption,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Sticky submit
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: AppButton(
                  label: AppStrings.submitAndSearch,
                  isLoading: _isSubmitting,
                  onPressed: _isSubmitting ? null : _submit,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final bool required;
  const _SectionLabel(this.label, {this.required = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (required)
            const Text(
              ' *',
              style: TextStyle(color: AppColors.error, fontSize: 14),
            ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationButton extends StatelessWidget {
  final String label;
  final String? address;
  final bool isOptional;
  final VoidCallback onTap;

  const _LocationButton({
    required this.label,
    required this.address,
    required this.onTap,
    this.isOptional = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasAddress = address != null && address!.isNotEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasAddress ? AppColors.border : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.location_on_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                hasAddress ? address! : (isOptional ? label : 'انتخاب از روی نقشه'),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 13,
                  fontWeight: hasAddress ? FontWeight.w600 : FontWeight.w400,
                  color: hasAddress ? AppColors.navy : AppColors.textHint,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.chevron_left_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
