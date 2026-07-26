class PaymentResult {
  final bool success;
  final String? transactionId;
  final String? authority;
  final String? errorMessage;

  const PaymentResult({
    required this.success,
    this.transactionId,
    this.authority,
    this.errorMessage,
  });
}

abstract class PaymentService {
  Future<PaymentResult> initiatePayment({
    required String requestId,
    required int amountIRT,
    required String description,
  });
}
