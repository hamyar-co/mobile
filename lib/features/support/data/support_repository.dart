import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/demo_mode_controller.dart';
import '../domain/support_ticket_model.dart';

/// In-memory list of demo support tickets. Shared by the data layer and
/// provider so the user can create/list/reply end-to-end without a backend.
final List<SupportTicketModel> _demoTickets = [
  SupportTicketModel(
    id: 'demo-ticket-1',
    subject: 'مشکل در پرداخت',
    lastMessage: 'پرداخت من انجام شد ولی سفیر تأیید نکرده.',
    status: SupportTicketStatus.answered,
    priority: SupportTicketPriority.high,
    updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
    messages: [
      SupportTicketMessage(
        id: 'm1',
        body: 'پرداخت من انجام شد ولی سفیر تأیید نکرده. لطفاً بررسی کنید.',
        fromSupport: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      ),
      SupportTicketMessage(
        id: 'm2',
        body: 'سلام، بررسی کردیم. مشکل از سمت سفیر بود که تأیید نکرده بود. مبلغ به کیف پول شما بازگشت داده شد.',
        fromSupport: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ],
  ),
  SupportTicketModel(
    id: 'demo-ticket-2',
    subject: 'تغییر شماره تلفن',
    lastMessage: 'چطور می‌توانم شماره تلفنم را تغییر دهم؟',
    status: SupportTicketStatus.open,
    priority: SupportTicketPriority.normal,
    updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    messages: [
      SupportTicketMessage(
        id: 'm3',
        body: 'چطور می‌توانم شماره تلفنم را تغییر دهم؟',
        fromSupport: false,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ],
  ),
];

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  return SupportRepository(ref);
});

class SupportRepository {
  final Ref _ref;

  SupportRepository(this._ref);

  bool get _isDemo => _ref.read(demoModeProvider);

  Future<List<SupportTicketModel>> listTickets() async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return List.of(_demoTickets);
    }
    return _demoTickets;
  }

  Future<SupportTicketModel?> getTicket(String id) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return _demoTickets.firstWhere(
        (t) => t.id == id,
        orElse: () => _demoTickets.first,
      );
    }
    return _demoTickets.firstWhere((t) => t.id == id);
  }

  Future<SupportTicketModel> createTicket({
    required String subject,
    required String body,
    required SupportTicketPriority priority,
  }) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final now = DateTime.now();
      final ticket = SupportTicketModel(
        id: 'demo-ticket-${now.millisecondsSinceEpoch}',
        subject: subject,
        lastMessage: body,
        status: SupportTicketStatus.open,
        priority: priority,
        updatedAt: now,
        messages: [
          SupportTicketMessage(
            id: 'msg-${now.millisecondsSinceEpoch}',
            body: body,
            fromSupport: false,
            createdAt: now,
          ),
        ],
      );
      _demoTickets.insert(0, ticket);
      return ticket;
    }
    return _demoTickets.first;
  }

  Future<SupportTicketModel> replyToTicket({
    required String ticketId,
    required String body,
  }) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final idx = _demoTickets.indexWhere((t) => t.id == ticketId);
      if (idx < 0) return _demoTickets.first;
      final existing = _demoTickets[idx];
      final now = DateTime.now();
      final updated = SupportTicketModel(
        id: existing.id,
        subject: existing.subject,
        lastMessage: body,
        status: existing.status,
        priority: existing.priority,
        updatedAt: now,
        messages: [
          ...existing.messages,
          SupportTicketMessage(
            id: 'msg-${now.millisecondsSinceEpoch}',
            body: body,
            fromSupport: false,
            createdAt: now,
          ),
        ],
      );
      _demoTickets[idx] = updated;
      return updated;
    }
    return _demoTickets.first;
  }
}
