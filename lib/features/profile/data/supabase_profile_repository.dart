import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/profile.dart';
import '../domain/profile_draft.dart';
import '../domain/profile_failure.dart';
import '../domain/profile_result.dart';
import '../domain/provider_profile.dart';
import '../domain/provider_profile_draft.dart';
import 'profile_repository.dart';

class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(this._supabase);

  final SupabaseClient _supabase;

  @override
  Future<ProfileResult<Profile?>> getCurrentProfile(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return ProfileResult.success(
        response == null ? null : Profile.fromJson(response),
      );
    } catch (_) {
      return const ProfileResult.failure(ProfileFailure.unknown());
    }
  }

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async {
    try {
      final response = await _supabase
          .from('profiles')
          .upsert(_draftToMap(draft))
          .select()
          .single();
      return ProfileResult.success(Profile.fromJson(response));
    } catch (_) {
      return const ProfileResult.failure(ProfileFailure.unknown());
    }
  }

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileByUserId(
    String userId,
  ) async {
    try {
      final response = await _supabase
          .from('provider_profiles')
          .select()
          .eq('profile_id', userId)
          .maybeSingle();
      return ProfileResult.success(
        response == null ? null : ProviderProfile.fromJson(response),
      );
    } catch (_) {
      return const ProfileResult.failure(ProfileFailure.unknown());
    }
  }

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft,
  ) async {
    try {
      final response = await _supabase
          .from('provider_profiles')
          .upsert(_providerDraftToMap(draft))
          .select()
          .single();
      return ProfileResult.success(ProviderProfile.fromJson(response));
    } catch (_) {
      return const ProfileResult.failure(ProfileFailure.unknown());
    }
  }

  Map<String, dynamic> _draftToMap(ProfileDraft draft) {
    return {
      'full_name': draft.fullName,
      'phone': draft.phone,
      if (draft.email != null) 'email': draft.email,
      if (draft.city != null) 'city': draft.city,
      if (draft.district != null) 'district': draft.district,
      if (draft.address != null) 'address': draft.address,
      'role': draft.role.name,
    };
  }

  Map<String, dynamic> _providerDraftToMap(ProviderProfileDraft draft) {
    return {
      'full_name': draft.fullName,
      'phone': draft.phone,
      if (draft.email != null) 'email': draft.email,
      'title': draft.title,
      'city': draft.city,
      'district': draft.district,
      if (draft.address != null) 'address': draft.address,
      'experience_years': draft.experienceYears,
      if (draft.description != null) 'description': draft.description,
      if (draft.categoryId != null) 'category_id': draft.categoryId,
      'working_districts': draft.workingDistricts,
    };
  }
}
