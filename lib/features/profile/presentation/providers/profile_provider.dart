import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/profile_repository.dart';
import '../../domain/profile_model.dart';

final profileProvider =
    AsyncNotifierProvider<ProfileNotifier, ProfileModel?>(ProfileNotifier.new);

class ProfileNotifier extends AsyncNotifier<ProfileModel?> {
  @override
  Future<ProfileModel?> build() async {
    try {
      final repository = ref.read(profileRepositoryProvider);
      return repository.getProfile();
    } catch (_) {
      return null;
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(profileRepositoryProvider);
      state = AsyncValue.data(await repository.getProfile());
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    final repository = ref.read(profileRepositoryProvider);
    final updated = await repository.updateProfile(data);
    state = AsyncValue.data(updated);
  }

  Future<void> uploadAvatar(String filePath) async {
    final repository = ref.read(profileRepositoryProvider);
    final avatarUrl = await repository.uploadAvatar(filePath);
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncValue.data(ProfileModel(
        id: current.id,
        phone: current.phone,
        name: current.name,
        email: current.email,
        avatarUrl: avatarUrl,
        nationalId: current.nationalId,
        isAmbassadorApproved: current.isAmbassadorApproved,
        rating: current.rating,
        totalJobs: current.totalJobs,
        totalRequests: current.totalRequests,
        createdAt: current.createdAt,
      ));
    }
  }
}
