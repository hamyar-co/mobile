import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/auth_repository.dart';

/// AsyncValue state for sending OTP. The data side carries the dev-only
/// OTP the gateway returns in non-prod (null in production), so the
/// login page can show it in a snackbar without a real SMS provider.
final otpSendingProvider =
    StateNotifierProvider<OtpSendingNotifier, AsyncValue<String?>>(
  (ref) => OtpSendingNotifier(ref),
);

class OtpSendingNotifier extends StateNotifier<AsyncValue<String?>> {
  final Ref ref;

  OtpSendingNotifier(this.ref) : super(const AsyncValue.data(null));

  /// Returns the dev-only OTP if the gateway surfaced one (non-prod
  /// only — null in production). The login page reads this from the
  /// return value AND the provider's `.value` afterwards, so it can
  /// both navigate to /otp and show the code in a snackbar.
  Future<String?> sendOtp(String phone) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(authRepositoryProvider);
      final response = await repository.sendOtp(phone);
      final devOtp = repository.extractDevOtp(response);
      state = AsyncValue.data(devOtp);
      return devOtp;
    } catch (err, stack) {
      state = AsyncValue.error(err, stack);
      rethrow;
    }
  }

  void resetState() {
    state = const AsyncValue.data(null);
  }
}
