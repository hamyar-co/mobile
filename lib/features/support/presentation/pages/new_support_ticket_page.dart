import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/strings.dart';
import '../../domain/support_ticket_model.dart';
import '../providers/support_provider.dart';

class NewSupportTicketPage extends ConsumerStatefulWidget {
  const NewSupportTicketPage({super.key});

  @override
  ConsumerState<NewSupportTicketPage> createState() =>
      _NewSupportTicketPageState();
}

class _NewSupportTicketPageState
    extends ConsumerState<NewSupportTicketPage> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();
  SupportTicketPriority _priority = SupportTicketPriority.normal;
  bool _isSending = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSending = true);
    try {
      final ticket = await ref
          .read(supportTicketsProvider.notifier)
          .create(
            subject: _subjectController.text.trim(),
            body: _bodyController.text.trim(),
            priority: _priority,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.ticketCreated)),
      );
      context.go('/support/${ticket.id}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.newTicket),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.navy,
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'یک سوال یا مشکل دارید؟',
                    textAlign: TextAlign.start,
                    style: AppTypography.title,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'تیم پشتیبانی همیار در سریع‌ترین زمان پاسخ می‌دهد.',
                    textAlign: TextAlign.start,
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    label: AppStrings.ticketSubject,
                    controller: _subjectController,
                    prefixIcon: Icons.subject_outlined,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'موضوع الزامی است';
                      }
                      if (v.trim().length < 5) {
                        return 'موضوع باید حداقل ۵ کاراکتر باشد';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: AppStrings.ticketMessage,
                    controller: _bodyController,
                    minLines: 4,
                    maxLines: 8,
                    maxLength: 1000,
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
                  const SizedBox(height: 20),
                  Text(
                    AppStrings.ticketPriority,
                    textAlign: TextAlign.right,
                    style: AppTypography.title.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: SupportTicketPriority.values.map((p) {
                      final selected = _priority == p;
                      return ChoiceChip(
                        label: Text(
                          p.label,
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            color: selected ? Colors.white : AppColors.navy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: selected,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surfaceVariant,
                        side: BorderSide(
                          color: selected ? AppColors.primary : AppColors.border,
                        ),
                        onSelected: (_) => setState(() => _priority = p),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: AppStrings.ticketSend,
              leadingIcon: Icons.send_outlined,
              isLoading: _isSending,
              onPressed: _isSending ? null : _submit,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
