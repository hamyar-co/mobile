/// Bank account belonging to an ambassador for the purpose of
/// withdrawing wallet funds. The [isVerified] field is sticky — once
/// it flips to true, the account is locked and can no longer be
/// edited (see CLAUDE.md "financial safety" / "non-negotiable
/// conventions").
class BankAccount {
  final String id;
  final String holderName;
  final String iban; // IR + 24 digits
  final String bankName;
  final String? phoneMatch;
  final bool isVerified;
  final DateTime createdAt;

  const BankAccount({
    required this.id,
    required this.holderName,
    required this.iban,
    required this.bankName,
    this.phoneMatch,
    this.isVerified = false,
    required this.createdAt,
  });

  bool get isLocked => isVerified;

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      id: json['id'] as String,
      holderName: (json['holderName'] ?? json['holder_name']) as String,
      iban: json['iban'] as String,
      bankName: (json['bankName'] ?? json['bank_name']) as String,
      phoneMatch: (json['phoneMatched'] ?? json['phone_matched'] ?? json['phoneMatch'])
          as String?,
      isVerified: (json['isVerified'] ?? json['is_verified'] ?? false) as bool,
      createdAt: DateTime.tryParse(
            (json['createdAt'] ?? json['created_at'] ?? '') as String,
          ) ??
          DateTime.now(),
    );
  }

  BankAccount copyWith({
    String? holderName,
    String? iban,
    String? bankName,
    String? phoneMatch,
    bool? isVerified,
  }) {
    return BankAccount(
      id: id,
      holderName: holderName ?? this.holderName,
      iban: iban ?? this.iban,
      bankName: bankName ?? this.bankName,
      phoneMatch: phoneMatch ?? this.phoneMatch,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt,
    );
  }
}
