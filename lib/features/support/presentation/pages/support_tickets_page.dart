import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../domain/support_ticket_model.dart';
import '../providers/support_provider.dart';
import 'support_ticket_detail_page.dart';

class SupportTicketsPage extends ConsumerWidget {
  const SupportTicketsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(supportTicketsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.supportTickets),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.navy,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/support/new'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          AppStrings.newTicket,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(supportTicketsProvider.notifier).refresh(),
        child: ticketsAsync.when(
          loading: () => const ShimmerLoading(itemHeight: 80, itemCount: 4),
          error: (e, _) => ErrorRetry(
            onRetry: () =>
                ref.read(supportTicketsProvider.notifier).refresh(),
          ),
          data: (tickets) {
            if (tickets.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 80),
                  EmptyState(
                    icon: Icons.support_agent_outlined,
                    title: AppStrings.ticketEmpty,
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: tickets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _TicketCard(ticket: tickets[i]),
            );
          },
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final SupportTicketModel ticket;

  const _TicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/support/${ticket.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _StatusIcon(status: ticket.status, priority: ticket.priority),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            ticket.subject,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusPill(status: ticket.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket.lastMessage,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: AppTypography.caption.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(ticket.updatedAt),
                          style: AppTypography.caption.copyWith(fontSize: 11),
                        ),
                        const Spacer(),
                        _PriorityDot(priority: ticket.priority),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  final SupportTicketStatus status;
  final SupportTicketPriority priority;

  const _StatusIcon({required this.status, required this.priority});

  @override
  Widget build(BuildContext context) {
    final icon = status == SupportTicketStatus.open
        ? Icons.support_agent_outlined
        : status == SupportTicketStatus.answered
            ? Icons.mark_email_read_outlined
            : Icons.task_alt_outlined;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: AppColors.primary, size: 24),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final SupportTicketStatus status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _statusConfig(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: config.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        config.label,
        style: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 10,
          color: config.fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatusChipConfig {
  final Color bg;
  final Color fg;
  final String label;
  const _StatusChipConfig(this.bg, this.fg, this.label);
}

_StatusChipConfig _statusConfig(SupportTicketStatus s) {
  switch (s) {
    case SupportTicketStatus.open:
      return _StatusChipConfig(
        const Color(0xFFFFF7E6),
        const Color(0xFFB45309),
        'باز',
      );
    case SupportTicketStatus.answered:
      return _StatusChipConfig(
        const Color(0xFFE0F2FE),
        const Color(0xFF0369A1),
        'پاسخ داده شده',
      );
    case SupportTicketStatus.closed:
      return _StatusChipConfig(
        const Color(0xFFECFDF5),
        const Color(0xFF047857),
        'بسته شده',
      );
  }
}

class _PriorityDot extends StatelessWidget {
  final SupportTicketPriority priority;
  const _PriorityDot({required this.priority});

  @override
  Widget build(BuildContext context) {
    final color = priority == SupportTicketPriority.high
        ? AppColors.error
        : priority == SupportTicketPriority.normal
            ? AppColors.warning
            : AppColors.success;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          priority.label,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 10,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ],
    );
  }
}

String _formatDate(DateTime dt) {
  final now = DateTime.now();
  final diff = now.difference(dt);
  if (diff.inMinutes < 1) return 'هم اکنون';
  if (diff.inMinutes < 60) return '${diff.inMinutes} دقیقه پیش';
  if (diff.inHours < 24) return '${diff.inHours} ساعت پیش';
  if (diff.inDays < 7) return '${diff.inDays} روز پیش';
  return DateFormat('yyyy/MM/dd').format(dt.toLocal());
}
