class WalletModel {
  final String id;
  final double balance;
  final double lockedBalance;
  final double totalBalance;

  const WalletModel({
    required this.id,
    required this.balance,
    required this.lockedBalance,
    this.totalBalance = 0,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    final balance = (json['balance'] as num).toDouble();
    final lockedBalance = (json['lockedBalance'] as num?)?.toDouble() ?? 0;
    return WalletModel(
      id: json['id'] as String,
      balance: balance,
      lockedBalance: lockedBalance,
      totalBalance: balance + lockedBalance,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'balance': balance,
      'lockedBalance': lockedBalance,
    };
  }
}
