import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/support_repository.dart';
import '../../domain/support_ticket_model.dart';

final supportTicketsProvider =
    AsyncNotifierProvider<SupportTicketsNotifier, List<SupportTicketModel>>(
  SupportTicketsNotifier.new,
);

class SupportTicketsNotifier
    extends AsyncNotifier<List<SupportTicketModel>> {
  @override
  Future<List<SupportTicketModel>> build() async {
    return ref.read(supportRepositoryProvider).listTickets();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(
      await ref.read(supportRepositoryProvider).listTickets(),
    );
  }

  Future<SupportTicketModel> create({
    required String subject,
    required String body,
    required SupportTicketPriority priority,
  }) async {
    final ticket = await ref.read(supportRepositoryProvider).createTicket(
          subject: subject,
          body: body,
          priority: priority,
        );
    state = AsyncValue.data([ticket, ...(state.valueOrNull ?? const [])]);
    return ticket;
  }
}

final supportTicketProvider = AsyncNotifierProvider.family<
    SupportTicketNotifier, SupportTicketModel?, String>(
  SupportTicketNotifier.new,
);

class SupportTicketNotifier
    extends FamilyAsyncNotifier<SupportTicketModel?, String> {
  @override
  Future<SupportTicketModel?> build(String id) async {
    return ref.read(supportRepositoryProvider).getTicket(id);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(
      await ref.read(supportRepositoryProvider).getTicket(arg),
    );
  }

  Future<SupportTicketModel> reply(String body) async {
    final updated = await ref
        .read(supportRepositoryProvider)
        .replyToTicket(ticketId: arg, body: body);
    state = AsyncValue.data(updated);
    return updated;
  }
}
