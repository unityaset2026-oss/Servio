import '../domain/profile.dart';
import '../domain/profile_draft.dart';
import '../domain/profile_result.dart';
import '../domain/provider_profile.dart';
import '../domain/provider_profile_draft.dart';

abstract class ProfileRepository {
  Future<ProfileResult<Profile?>> getCurrentProfile(String userId);
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft);
  Future<ProfileResult<ProviderProfile?>> getProviderProfileByUserId(
    String userId,
  );
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft,
  );
}
