enum SupportTicketPriority { low, normal, high }

extension SupportTicketPriorityX on SupportTicketPriority {
  String get value {
    switch (this) {
      case SupportTicketPriority.low:
        return 'low';
      case SupportTicketPriority.normal:
        return 'normal';
      case SupportTicketPriority.high:
        return 'high';
    }
  }

  String get label {
    switch (this) {
      case SupportTicketPriority.low:
        return 'کم';
      case SupportTicketPriority.normal:
        return 'معمولی';
      case SupportTicketPriority.high:
        return 'بالا';
    }
  }

  static SupportTicketPriority fromString(String? s) {
    switch (s) {
      case 'low':
        return SupportTicketPriority.low;
      case 'high':
        return SupportTicketPriority.high;
      default:
        return SupportTicketPriority.normal;
    }
  }
}

enum SupportTicketStatus { open, answered, closed }

extension SupportTicketStatusX on SupportTicketStatus {
  String get value {
    switch (this) {
      case SupportTicketStatus.open:
        return 'open';
      case SupportTicketStatus.answered:
        return 'answered';
      case SupportTicketStatus.closed:
        return 'closed';
    }
  }

  String get label {
    switch (this) {
      case SupportTicketStatus.open:
        return 'باز';
      case SupportTicketStatus.answered:
        return 'پاسخ داده شده';
      case SupportTicketStatus.closed:
        return 'بسته شده';
    }
  }

  static SupportTicketStatus fromString(String? s) {
    switch (s) {
      case 'answered':
        return SupportTicketStatus.answered;
      case 'closed':
        return SupportTicketStatus.closed;
      default:
        return SupportTicketStatus.open;
    }
  }
}

class SupportTicketModel {
  final String id;
  final String subject;
  final String lastMessage;
  final SupportTicketStatus status;
  final SupportTicketPriority priority;
  final DateTime updatedAt;
  final List<SupportTicketMessage> messages;

  const SupportTicketModel({
    required this.id,
    required this.subject,
    required this.lastMessage,
    required this.status,
    required this.priority,
    required this.updatedAt,
    this.messages = const [],
  });

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketModel(
      id: json['id'] as String,
      subject: (json['subject'] as String?) ?? '—',
      lastMessage: (json['lastMessage'] as String?) ??
          (json['body'] as String? ?? ''),
      status: SupportTicketStatusX.fromString(json['status'] as String?),
      priority: SupportTicketPriorityX.fromString(
        json['priority'] as String?,
      ),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      messages: ((json['messages'] as List<dynamic>?) ?? const [])
          .map((e) => SupportTicketMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SupportTicketMessage {
  final String id;
  final String body;
  final bool fromSupport;
  final DateTime createdAt;

  const SupportTicketMessage({
    required this.id,
    required this.body,
    required this.fromSupport,
    required this.createdAt,
  });

  factory SupportTicketMessage.fromJson(Map<String, dynamic> json) {
    return SupportTicketMessage(
      id: json['id'] as String,
      body: (json['body'] as String?) ?? '',
      fromSupport: json['fromSupport'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
