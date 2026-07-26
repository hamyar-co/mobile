import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/demo_mode_controller.dart';
import '../../../core/network/dio_client.dart';
import 'landing_api.dart';

final landingRepositoryProvider = Provider<LandingRepository>((ref) {
  final dio = ref.read(dioClientProvider);
  return LandingRepository(LandingApi(dio), ref);
});

class LandingRepository {
  final LandingApi _api;
  final Ref _ref;

  LandingRepository(this._api, this._ref);

  bool get _isDemo => _ref.read(demoModeProvider);

  Future<Map<String, dynamic>> getLanding() async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return {
        'sections': [
          {'key': 'hero', 'title': 'به همیار خوش آمدید'},
          {'key': 'features', 'title': 'ویژگی‌ها'},
        ],
      };
    }
    final response = await _api.getLandingSections();
    return response['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getLandingSection(String section) async {
    if (_isDemo) {
      return {'key': section, 'title': section};
    }
    final response = await _api.getLandingSection(section);
    return response['data'] as Map<String, dynamic>;
  }
}
