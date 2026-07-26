import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';

/// AsyncValue state for OTP verification
final otpVerificationProvider =
    StateNotifierProvider<OtpVerificationNotifier, AsyncValue<void>>(
  (ref) => OtpVerificationNotifier(ref),
);

class OtpVerificationNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  OtpVerificationNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<void> verifyOtp({
    required String phone,
    required String otp,
    String? name,
  }) async {
    state = const AsyncValue.loading();
    try {
      // Use AuthNotifier to verify OTP - this also saves tokens and updates auth state
      await ref.read(authNotifierProvider.notifier).verifyOtp(phone, otp, name: name);

      state = const AsyncValue.data(null);
    } catch (err, stack) {
      state = AsyncValue.error(err, stack);
      rethrow;
    }
  }

  void resetState() {
    state = const AsyncValue.data(null);
  }
}
