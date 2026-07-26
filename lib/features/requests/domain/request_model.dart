enum RequestStatus {
  open,
  bidding,
  accepted,
  inProgress,
  pendingConfirmation,
  completed,
  cancelled,
  pendingCancellation,
  expired,
  disputed;

  String get value {
    switch (this) {
      case RequestStatus.open:
        return 'open';
      case RequestStatus.bidding:
        return 'bidding';
      case RequestStatus.accepted:
        return 'accepted';
      case RequestStatus.inProgress:
        return 'in_progress';
      case RequestStatus.pendingConfirmation:
        return 'pending_confirmation';
      case RequestStatus.completed:
        return 'completed';
      case RequestStatus.cancelled:
        return 'cancelled';
      case RequestStatus.pendingCancellation:
        return 'pending_cancellation';
      case RequestStatus.expired:
        return 'expired';
      case RequestStatus.disputed:
        return 'disputed';
    }
  }

  String get label {
    switch (this) {
      case RequestStatus.open:
        return 'باز';
      case RequestStatus.bidding:
        return 'در انتظار پیشنهاد';
      case RequestStatus.accepted:
        return 'پذیرفته شده';
      case RequestStatus.inProgress:
        return 'در حال انجام';
      case RequestStatus.pendingConfirmation:
        return 'در انتظار تأیید';
      case RequestStatus.completed:
        return 'تکمیل شده';
      case RequestStatus.cancelled:
        return 'لغو شده';
      case RequestStatus.pendingCancellation:
        return 'در انتظار تأیید لغو';
      case RequestStatus.expired:
        return 'منقضی شده';
      case RequestStatus.disputed:
        return 'مختومه';
    }
  }

  bool get isActive {
    switch (this) {
      case RequestStatus.open:
      case RequestStatus.bidding:
      case RequestStatus.accepted:
      case RequestStatus.inProgress:
      case RequestStatus.pendingConfirmation:
        return true;
      default:
        return false;
    }
  }

  bool get isCompleted => this == RequestStatus.completed;
  bool get isCancelled =>
      this == RequestStatus.cancelled ||
      this == RequestStatus.expired ||
      this == RequestStatus.disputed ||
      this == RequestStatus.pendingCancellation;
  bool get canCancel =>
      this == RequestStatus.open ||
      this == RequestStatus.bidding ||
      this == RequestStatus.accepted ||
      this == RequestStatus.inProgress ||
      this == RequestStatus.pendingConfirmation;
  bool get canAccept =>
      this == RequestStatus.open || this == RequestStatus.bidding;
  bool get canStartWork =>
      this == RequestStatus.accepted;
  bool get canCompleteWork =>
      this == RequestStatus.inProgress || this == RequestStatus.pendingConfirmation;

  static RequestStatus fromString(String status) {
    switch (status) {
      case 'open':
        return RequestStatus.open;
      case 'bidding':
        return RequestStatus.bidding;
      case 'accepted':
        return RequestStatus.accepted;
      case 'in_progress':
        return RequestStatus.inProgress;
      case 'pending_confirmation':
        return RequestStatus.pendingConfirmation;
      case 'completed':
        return RequestStatus.completed;
      case 'cancelled':
        return RequestStatus.cancelled;
      case 'pending_cancellation':
        return RequestStatus.pendingCancellation;
      case 'expired':
        return RequestStatus.expired;
      case 'disputed':
        return RequestStatus.disputed;
      default:
        return RequestStatus.open;
    }
  }
}

class RequestModel {
  final String id;
  final String customerId;
  final String? ambassadorId;
  final String title;
  final String description;
  final String category;
  final RequestStatus status;
  final double budgetMin;
  final double? finalPrice;
  final double originLat;
  final double originLng;
  final String originAddress;
  final double? destLat;
  final double? destLng;
  final String city;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? customerName;
  final String? customerAvatar;
  final String? customerPhone;
  final String? ambassadorName;
  final String? ambassadorAvatar;
  final String? ambassadorPhone;
  final double? ambassadorRating;
  final bool? hasRated;

  const RequestModel({
    required this.id,
    required this.customerId,
    this.ambassadorId,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.budgetMin,
    this.finalPrice,
    required this.originLat,
    required this.originLng,
    required this.originAddress,
    this.destLat,
    this.destLng,
    required this.city,
    required this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
    this.customerName,
    this.customerAvatar,
    this.customerPhone,
    this.ambassadorName,
    this.ambassadorAvatar,
    this.ambassadorPhone,
    this.ambassadorRating,
    this.hasRated,
  });

  factory RequestModel.fromJson(Map<String, dynamic> json) {
    return RequestModel(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      ambassadorId: json['ambassadorId'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      status: RequestStatus.fromString(json['status'] as String),
      budgetMin: (json['budgetMin'] as num).toDouble(),
      finalPrice: (json['finalPrice'] as num?)?.toDouble(),
      originLat: (json['originLat'] as num).toDouble(),
      originLng: (json['originLng'] as num).toDouble(),
      originAddress: json['originAddress'] as String,
      destLat: (json['destLat'] as num?)?.toDouble(),
      destLng: (json['destLng'] as num?)?.toDouble(),
      city: json['city'] as String? ?? 'Urmia',
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      customerName: json['customerName'] as String?,
      customerAvatar: json['customerAvatar'] as String?,
      customerPhone: json['customerPhone'] as String?,
      ambassadorName: json['ambassadorName'] as String?,
      ambassadorAvatar: json['ambassadorAvatar'] as String?,
      ambassadorPhone: json['ambassadorPhone'] as String?,
      ambassadorRating: (json['ambassadorRating'] as num?)?.toDouble(),
      hasRated: json['hasRated'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'ambassadorId': ambassadorId,
      'title': title,
      'description': description,
      'category': category,
      'status': status.value,
      'budgetMin': budgetMin,
      'finalPrice': finalPrice,
      'originLat': originLat,
      'originLng': originLng,
      'originAddress': originAddress,
      'destLat': destLat,
      'destLng': destLng,
      'city': city,
      'expiresAt': expiresAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'customerName': customerName,
      'customerAvatar': customerAvatar,
      'customerPhone': customerPhone,
      'ambassadorName': ambassadorName,
      'ambassadorAvatar': ambassadorAvatar,
      'ambassadorPhone': ambassadorPhone,
      'ambassadorRating': ambassadorRating,
      'hasRated': hasRated,
    };
  }
}
