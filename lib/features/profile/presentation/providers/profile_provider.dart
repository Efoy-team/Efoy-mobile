import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/services/secure_storage/token_storage.dart';
// MOCK-ONLY: remove when real API is connected
import '../../../../mock/mock_profile_repository.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../data/models/patient_profile.dart';
import '../../data/models/update_profile_request.dart';
import '../../data/repositories/api_profile_repository.dart';
import '../../domain/repositories/profile_repository.dart';

/// Repository provider for the signed-in patient's profile.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  // MOCK-ONLY: remove when real API is connected
  if (AppConfig.useMockApi) {
    final tokenStorage = ref.watch(tokenStorageProvider);
    return MockProfileRepository(readSession: tokenStorage.readSession);
  }
  return ApiProfileRepository(ref.watch(dioProvider));
});

/// Manages loading, refreshing, and updating the patient profile.
class ProfileNotifier extends AsyncNotifier<PatientProfile> {
  @override
  Future<PatientProfile> build() async {
    // Re-run profile loading whenever the authenticated user changes.
    ref.watch(authProvider);
    final repo = ref.read(profileRepositoryProvider);
    return repo.getMyProfile();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(profileRepositoryProvider);
      return repo.getMyProfile();
    });
  }

  Future<PatientProfile> updateProfile(UpdateProfileRequest request) async {
    final repo = ref.read(profileRepositoryProvider);
    final updated = await repo.updateMyProfile(request);
    state = AsyncData(updated);
    return updated;
  }
}

final profileProvider = AsyncNotifierProvider<ProfileNotifier, PatientProfile>(
  ProfileNotifier.new,
);
