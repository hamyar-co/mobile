enum BidStatus {
  pending,
  accepted,
  rejected,
  expired;

  String get value {
    switch (this) {
      case BidStatus.pending:
        return 'pending';
      case BidStatus.accepted:
        return 'accepted';
      case BidStatus.rejected:
        return 'rejected';
      case BidStatus.expired:
        return 'expired';
    }
  }

  static BidStatus fromString(String status) {
    switch (status) {
      case 'pending':
        return BidStatus.pending;
      case 'accepted':
        return BidStatus.accepted;
      case 'rejected':
        return BidStatus.rejected;
      case 'expired':
        return BidStatus.expired;
      default:
        return BidStatus.pending;
    }
  }
}

class BidModel {
  final String id;
  final String requestId;
  final String ambassadorId;
  final String ambassadorName;
  final String? ambassadorAvatar;
  final double price;
  final String? message;
  final int? etaMinutes;
  final BidStatus status;
  final double rating;
  final int totalJobs;
  final DateTime createdAt;

  const BidModel({
    required this.id,
    required this.requestId,
    required this.ambassadorId,
    required this.ambassadorName,
    this.ambassadorAvatar,
    required this.price,
    this.message,
    this.etaMinutes,
    required this.status,
    this.rating = 0,
    this.totalJobs = 0,
    required this.createdAt,
  });

  factory BidModel.fromJson(Map<String, dynamic> json) {
    return BidModel(
      id: json['id'] as String,
      requestId: json['requestId'] as String,
      ambassadorId: json['ambassadorId'] as String,
      ambassadorName: json['ambassadorName'] as String? ?? 'همیار',
      ambassadorAvatar: json['ambassadorAvatar'] as String?,
      price: (json['price'] as num).toDouble(),
      message: json['message'] as String?,
      etaMinutes: json['etaMinutes'] as int?,
      status: BidStatus.fromString(json['status'] as String? ?? 'pending'),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      totalJobs: json['totalJobs'] as int? ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requestId': requestId,
      'ambassadorId': ambassadorId,
      'ambassadorName': ambassadorName,
      'ambassadorAvatar': ambassadorAvatar,
      'price': price,
      'message': message,
      'etaMinutes': etaMinutes,
      'status': status.value,
      'rating': rating,
      'totalJobs': totalJobs,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
