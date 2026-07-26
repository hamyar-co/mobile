import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/payment_repository.dart';
import '../../domain/wallet_model.dart';
import '../../domain/transaction_model.dart';

final walletProvider =
    AsyncNotifierProvider<WalletNotifier, WalletModel?>(WalletNotifier.new);

class WalletNotifier extends AsyncNotifier<WalletModel?> {
  @override
  Future<WalletModel?> build() async {
    try {
      final repository = ref.read(paymentRepositoryProvider);
      return repository.getWallet();
    } catch (_) {
      return null;
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    final repository = ref.read(paymentRepositoryProvider);
    state = AsyncValue.data(await repository.getWallet());
  }
}

final transactionsProvider = AsyncNotifierProvider<TransactionsNotifier,
    List<TransactionModel>>(TransactionsNotifier.new);

class TransactionsNotifier extends AsyncNotifier<List<TransactionModel>> {
  @override
  Future<List<TransactionModel>> build() async {
    final repository = ref.read(paymentRepositoryProvider);
    final result = await repository.getTransactions();
    return result.transactions;
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    final repository = ref.read(paymentRepositoryProvider);
    final result = await repository.getTransactions();
    state = AsyncValue.data(result.transactions);
  }
}

final chargeWalletProvider =
    FutureProvider.family<Map<String, dynamic>, int>((ref, amount) async {
  final repository = ref.read(paymentRepositoryProvider);
  return repository.chargeWallet(amount);
});
