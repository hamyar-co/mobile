import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/config/demo_data.dart';
import '../../../core/config/demo_mode_controller.dart';
import '../../../core/network/dio_client.dart';
import '../domain/profile_model.dart';
import 'profile_api.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final dio = ref.read(dioClientProvider);
  return ProfileRepository(ProfileApi(dio), ref);
});

class ProfileRepository {
  final ProfileApi _api;
  final Ref _ref;

  ProfileRepository(this._api, this._ref);

  bool get _isDemo => _ref.read(demoModeProvider);

  Future<ProfileModel> getProfile() async {
    if (_isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return ProfileModel.fromJson(DemoData.profile());
    }
    final response = await _api.getProfile();
    final data = response['data'] as Map<String, dynamic>;
    return ProfileModel.fromJson(data);
  }

  Future<ProfileModel> updateProfile(Map<String, dynamic> data) async {
    final response = await _api.updateProfile(data);
    final responseData = response['data'] as Map<String, dynamic>;
    return ProfileModel.fromJson(responseData);
  }

  Future<String> uploadAvatar(String filePath) async {
    final response = await _api.uploadAvatar(filePath);
    final data = response['data'] as Map<String, dynamic>;
    return data['avatarUrl'] as String;
  }
}
