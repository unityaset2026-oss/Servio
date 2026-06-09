import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/user_role.dart';
import '../../domain/profile.dart';
import '../../domain/profile_failure.dart';
import '../../domain/provider_profile.dart';
import 'profile_providers.dart';

class ProfileViewState {
  const ProfileViewState({
    this.profile,
    this.providerProfile,
    this.isLoading = false,
    this.failure,
  });

  final Profile? profile;
  final ProviderProfile? providerProfile;
  final bool isLoading;
  final ProfileFailure? failure;
}

final profileViewProvider =
    FutureProvider.family<ProfileViewState, String>((ref, userId) async {
  final repository = ref.watch(profileRepositoryProvider);

  final profileResult = await repository.getCurrentProfile(userId);
  final profile = profileResult.when(
    success: (data) => data,
    failure: (failure) => null,
  );

  if (profile == null) {
    return const ProfileViewState(isLoading: false);
  }

  if (profile.role != UserRole.provider) {
    return ProfileViewState(profile: profile, isLoading: false);
  }

  final providerResult = await repository.getProviderProfileByUserId(userId);
  final providerProfile = providerResult.when(
    success: (data) => data,
    failure: (_) => null,
  );

  return ProfileViewState(
    profile: profile,
    providerProfile: providerProfile,
    isLoading: false,
  );
});
