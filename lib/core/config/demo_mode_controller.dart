import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

/// Runtime, persisted toggle for demo vs live mode.
///
/// On first launch we read [AppConfig.isDemo] as the seed value. From then
/// on the value is stored in [SharedPreferences] and survives app restarts.
/// The user can flip it from the Settings page.
///
/// Repositories and the socket service read the value through
/// [demoModeProvider] — never the [AppConfig.isDemo] constant directly.
/// That constant is only used as a compile-time default on first run.
class DemoModeController extends StateNotifier<bool> {
  static const _storageKey = 'hamyar.is_demo_mode';

  DemoModeController(bool initial) : super(initial);

  static Future<DemoModeController> create() async {
    final prefs = await SharedPreferences.getInstance();
    final persisted = prefs.getBool(_storageKey);
    return DemoModeController(persisted ?? AppConfig.isDemo);
  }

  Future<void> setDemoMode(bool value) async {
    if (state == value) return;
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_storageKey, value);
  }

  Future<void> toggle() => setDemoMode(!state);
}

final demoModeProvider =
    StateNotifierProvider<DemoModeController, bool>((ref) {
  throw UnimplementedError(
    'demoModeProvider must be overridden at app boot with the persisted value. '
    'See app.dart for the override.',
  );
});

bool useDemo(Ref ref) => ref.read(demoModeProvider);
