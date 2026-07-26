import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/demo_mode_controller.dart';
import '../../data/payment_repository.dart';
import '../../domain/bank_account_model.dart';

final bankAccountProvider =
    StateNotifierProvider<BankAccountNotifier, AsyncValue<BankAccount?>>((ref) {
  return BankAccountNotifier(ref);
});

class BankAccountNotifier extends StateNotifier<AsyncValue<BankAccount?>> {
  final Ref _ref;

  BankAccountNotifier(this._ref) : super(const AsyncValue.data(null)) {
    load();
  }

  PaymentRepository get _repo => _ref.read(paymentRepositoryProvider);
  bool get _isDemo => _ref.read(demoModeProvider);

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final account = await _repo.getBankAccount();
      state = AsyncValue.data(account);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Validates holder name against profile, creates account, then soft-verifies.
  Future<BankAccount> addAccount({
    required String holderName,
    required String iban,
    required String bankName,
    required String profileName,
    required String profilePhone,
  }) async {
    final cleanedIban = iban.replaceAll(' ', '').toUpperCase();
    if (!RegExp(r'^IR[0-9]{24}$').hasMatch(cleanedIban)) {
      throw 'شماره شبا باید با IR شروع شود و ۲۴ رقم باشد';
    }
    if (holderName.trim() != profileName.trim()) {
      throw 'نام صاحب حساب با نام پروفایل شما مطابقت ندارد';
    }
    if (profilePhone.isEmpty) {
      throw 'شماره تلفن پروفایل شما ثبت نشده است';
    }

    final account = await _repo.createBankAccount(
      holderName: holderName.trim(),
      iban: cleanedIban,
      bankName: bankName.trim(),
    );
    final verified = await _repo.verifyBankAccount();
    state = AsyncValue.data(verified ?? account);
    return verified ?? account;
  }

  void assertCanEdit() {
    final current = state.valueOrNull;
    if (current?.isVerified == true) {
      throw 'این حساب پس از تأیید قفل شده و دیگر قابل ویرایش نیست';
    }
  }

  void clear() {
    if (_isDemo) {
      state = const AsyncValue.data(null);
    }
  }
}
