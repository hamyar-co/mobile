import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../domain/support_ticket_model.dart';
import '../providers/support_provider.dart';

class SupportTicketDetailPage extends ConsumerStatefulWidget {
  final String ticketId;

  const SupportTicketDetailPage({super.key, required this.ticketId});

  @override
  ConsumerState<SupportTicketDetailPage> createState() =>
      _SupportTicketDetailPageState();
}

class _SupportTicketDetailPageState
    extends ConsumerState<SupportTicketDetailPage> {
  final _replyController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _replyController.text.trim();
    if (text.isEmpty || _isSending) return;
    setState(() => _isSending = true);
    try {
      await ref
          .read(supportTicketProvider(widget.ticketId).notifier)
          .reply(text);
      _replyController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('پاسخ ارسال شد')),
        );
      }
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
    final ticketAsync = ref.watch(supportTicketProvider(widget.ticketId));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.ticketConversation),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.navy,
        centerTitle: true,
      ),
      body: ticketAsync.when(
        loading: () => const ShimmerLoading(itemHeight: 100, itemCount: 3),
        error: (e, _) => Center(child: Text('خطا: $e')),
        data: (ticket) {
          if (ticket == null) {
            return const Center(child: Text(AppStrings.profileNotFound));
          }
          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      ticket.subject,
                      style: AppTypography.title.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      alignment: WrapAlignment.end,
                      children: [
                        _MetaChip(
                          icon: Icons.flag_outlined,
                          label: ticket.priority.label,
                          color: ticket.priority == SupportTicketPriority.high
                              ? AppColors.error
                              : AppColors.warning,
                        ),
                        _MetaChip(
                          icon: Icons.info_outline,
                          label: ticket.status.label,
                          color: AppColors.primary,
                        ),
                        _MetaChip(
                          icon: Icons.access_time_rounded,
                          label: DateFormat('yyyy/MM/dd - HH:mm')
                              .format(ticket.updatedAt.toLocal()),
                          color: AppColors.textHint,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: ticket.messages.length,
                  itemBuilder: (_, i) {
                    final msg = ticket.messages[i];
                    return _MessageBubble(
                      message: msg,
                      isMine: !msg.fromSupport,
                    );
                  },
                ),
              ),
              _buildReplyBar(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReplyBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            AppButton(
              label: AppStrings.ticketAddReply,
              variant: AppButtonVariant.primary,
              width: 90,
              isLoading: _isSending,
              onPressed: _isSending ? null : _send,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppTextField(
                hint: 'پاسخ خود را بنویسید...',
                controller: _replyController,
                maxLines: 3,
                minLines: 1,
                onSubmitted: (_) => _send(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final SupportTicketMessage message;
  final bool isMine;

  const _MessageBubble({required this.message, required this.isMine});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment:
          isMine ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMine ? AppColors.primary : Colors.white,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(14),
            topEnd: const Radius.circular(14),
            bottomStart: Radius.circular(isMine ? 2 : 14),
            bottomEnd: Radius.circular(isMine ? 14 : 2),
          ),
          border: isMine ? null : Border.all(color: AppColors.border),
          boxShadow: isMine
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              isMine ? 'شما' : 'پشتیبانی',
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isMine ? Colors.white70 : AppColors.textHint,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message.body,
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 14,
                color: isMine ? Colors.white : AppColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                DateFormat('HH:mm').format(message.createdAt.toLocal()),
                style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 10,
                  color: isMine ? Colors.white60 : AppColors.textHint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Icon(icon, size: 12, color: color),
        ],
      ),
    );
  }
}
