import 'package:dio/dio.dart';

class PaymentApi {
  final Dio _dio;
  PaymentApi(this._dio);

  Future<Map<String, dynamic>> getWallet() async {
    final r = await _dio.get<Map<String, dynamic>>('/payment/wallet');
    return r.data!;
  }

  Future<Map<String, dynamic>> chargeWallet(int amount) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/payment/wallet/charge',
      data: {'amount': amount},
    );
    return r.data!;
  }

  Future<Map<String, dynamic>> getTransactions({
    int page = 1,
    int limit = 20,
  }) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/payment/transactions',
      queryParameters: {'page': page, 'limit': limit},
    );
    return r.data!;
  }

  Future<Map<String, dynamic>> initiatePayment({
    required String requestId,
    required int amountIRT,
    required String description,
  }) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/payment/initiate',
      data: {'requestId': requestId, 'amount': amountIRT, 'description': description},
    );
    return r.data!;
  }

  Future<Map<String, dynamic>> verifyPayment(String authority) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/payment/verify',
      data: {'authority': authority},
    );
    return r.data!;
  }

  Future<Map<String, dynamic>?> getBankAccount() async {
    final r = await _dio.get<Map<String, dynamic>>('/payment/bank-account');
    return r.data?['data'] as Map<String, dynamic>?;
  }

  Future<Map<String, dynamic>> createBankAccount({
    required String holderName,
    required String iban,
    required String bankName,
  }) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/payment/bank-account',
      data: {
        'holderName': holderName,
        'iban': iban,
        'bankName': bankName,
      },
    );
    return r.data!;
  }

  Future<Map<String, dynamic>> verifyBankAccount() async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/payment/bank-account/verify',
    );
    return r.data!;
  }

  Future<Map<String, dynamic>> withdraw(int amount) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/payment/wallet/withdraw',
      data: {'amount': amount},
    );
    return r.data!;
  }
}
