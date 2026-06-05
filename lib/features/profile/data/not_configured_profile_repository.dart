import '../domain/profile.dart';
import '../domain/profile_draft.dart';
import '../domain/profile_failure.dart';
import '../domain/profile_result.dart';
import '../domain/provider_profile.dart';
import '../domain/provider_profile_draft.dart';
import 'profile_repository.dart';

class NotConfiguredProfileRepository implements ProfileRepository {
  const NotConfiguredProfileRepository();

  @override
  Future<ProfileResult<Profile?>> getCurrentProfile(String userId) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileByUserId(
    String userId,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }
}
