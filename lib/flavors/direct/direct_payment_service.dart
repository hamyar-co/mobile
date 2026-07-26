import '../../../core/payment/payment_service.dart';

class DirectPaymentService implements PaymentService {
  @override
  Future<PaymentResult> initiatePayment({
    required String requestId,
    required int amountIRT,
    required String description,
  }) async {
    // ZarinPal integration would go here
    // In a real implementation, this would:
    // 1. Request a payment authority from ZarinPal API
    // 2. Open a WebView with the ZarinPal payment page
    // 3. Handle the callback with the authority
    // 4. Verify the payment with the authority

    await Future<void>.delayed(const Duration(seconds: 2));

    return const PaymentResult(
      success: true,
      transactionId: 'txn_direct_placeholder',
      authority: 'auth_placeholder',
    );
  }
}
