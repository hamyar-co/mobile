enum TransactionType {
  deposit,
  withdraw,
  escrowHold,
  escrowRelease,
  escrowReverse,
  commission;

  String get value {
    switch (this) {
      case TransactionType.deposit:
        return 'deposit';
      case TransactionType.withdraw:
        return 'withdraw';
      case TransactionType.escrowHold:
        return 'escrow_hold';
      case TransactionType.escrowRelease:
        return 'escrow_release';
      case TransactionType.escrowReverse:
        return 'escrow_reverse';
      case TransactionType.commission:
        return 'commission';
    }
  }

  String get label {
    switch (this) {
      case TransactionType.deposit:
        return 'واریز';
      case TransactionType.withdraw:
        return 'برداشت';
      case TransactionType.escrowHold:
        return 'مسدود شدن امانت';
      case TransactionType.escrowRelease:
        return 'آزادسازی امانت';
      case TransactionType.escrowReverse:
        return 'برگشت امانت';
      case TransactionType.commission:
        return 'کارمزد';
    }
  }

  static TransactionType fromString(String type) {
    switch (type) {
      case 'deposit':
        return TransactionType.deposit;
      case 'withdraw':
        return TransactionType.withdraw;
      case 'escrow_hold':
        return TransactionType.escrowHold;
      case 'escrow_release':
        return TransactionType.escrowRelease;
      case 'escrow_reverse':
        return TransactionType.escrowReverse;
      case 'commission':
        return TransactionType.commission;
      default:
        return TransactionType.deposit;
    }
  }
}

class TransactionModel {
  final String id;
  final String walletId;
  final TransactionType type;
  final double amount;
  final String status;
  final String? referenceId;
  final String? description;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    required this.walletId,
    required this.type,
    required this.amount,
    required this.status,
    this.referenceId,
    this.description,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      walletId: json['walletId'] as String,
      type: TransactionType.fromString(json['type'] as String),
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String? ?? 'completed',
      referenceId: json['referenceId'] as String?,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'walletId': walletId,
      'type': type.value,
      'amount': amount,
      'status': status,
      'referenceId': referenceId,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
