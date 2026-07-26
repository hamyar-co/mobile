import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/config/demo_data.dart';
import '../../../core/config/demo_mode_controller.dart';
import '../../../core/network/dio_client.dart';
import '../domain/wallet_model.dart';
import '../domain/transaction_model.dart';
import '../domain/bank_account_model.dart';
import 'payment_api.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  final dio = ref.read(dioClientProvider);
  return PaymentRepository(PaymentApi(dio), ref);
});

class PaymentRepository {
  final PaymentApi _api;
  final Ref _ref;

  PaymentRepository(this._api, this._ref);

  bool get _isDemo => _ref.read(demoModeProvider);

  Future<WalletModel> getWallet() async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return WalletModel.fromJson(DemoData.wallet());
    }
    final response = await _api.getWallet();
    final data = response['data'] as Map<String, dynamic>;
    return WalletModel.fromJson(data);
  }

  Future<Map<String, dynamic>> chargeWallet(int amount) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return {'success': true, 'amount': amount};
    }
    return await _api.chargeWallet(amount);
  }

  Future<TransactionsResult> getTransactions({
    int page = 1,
    int limit = 20,
  }) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      final rows = DemoData.transactions();
      return TransactionsResult(
        transactions: rows.map(TransactionModel.fromJson).toList(),
        total: rows.length,
        page: page,
      );
    }
    final response = await _api.getTransactions(page: page, limit: limit);
    final data = response['data'] as List<dynamic>;
    final meta = response['meta'] as Map<String, dynamic>?;
    return TransactionsResult(
      transactions: data
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: meta?['total'] as int? ?? data.length,
      page: meta?['page'] as int? ?? page,
    );
  }

  Future<Map<String, dynamic>> initiatePayment({
    required String requestId,
    required int amountIRT,
    required String description,
  }) async {
    return await _api.initiatePayment(
      requestId: requestId,
      amountIRT: amountIRT,
      description: description,
    );
  }

  BankAccount? _demoBank;

  Future<BankAccount?> getBankAccount() async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return _demoBank;
    }
    final data = await _api.getBankAccount();
    if (data == null) return null;
    return BankAccount.fromJson(data);
  }

  Future<BankAccount> createBankAccount({
    required String holderName,
    required String iban,
    required String bankName,
  }) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      _demoBank = BankAccount(
        id: 'ba-${DateTime.now().millisecondsSinceEpoch}',
        holderName: holderName,
        iban: iban,
        bankName: bankName,
        phoneMatch: null,
        isVerified: false,
        createdAt: DateTime.now(),
      );
      return _demoBank!;
    }
    final response = await _api.createBankAccount(
      holderName: holderName,
      iban: iban,
      bankName: bankName,
    );
    final data = (response['data'] ?? response) as Map<String, dynamic>;
    return BankAccount.fromJson(data);
  }

  Future<BankAccount?> verifyBankAccount() async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (_demoBank == null) return null;
      _demoBank = _demoBank!.copyWith(isVerified: true);
      return _demoBank;
    }
    final response = await _api.verifyBankAccount();
    final data = response['data'] as Map<String, dynamic>?;
    if (data == null) return null;
    return BankAccount.fromJson(data);
  }

  Future<Map<String, dynamic>> withdraw(int amount) async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (_demoBank?.isVerified != true) {
        throw 'برای برداشت ابتدا حساب بانکی تأییدشده ثبت کنید';
      }
      return {'success': true, 'amount': amount};
    }
    return _api.withdraw(amount);
  }
}

class TransactionsResult {
  final List<TransactionModel> transactions;
  final int total;
  final int page;

  const TransactionsResult({
    required this.transactions,
    required this.total,
    required this.page,
  });
}
