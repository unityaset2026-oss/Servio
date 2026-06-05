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
          .upsert(_profileDraftToMap(draft))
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
      await _supabase
          .from('profiles')
          .upsert(_providerDraftToProfileMap(draft))
          .select()
          .single();

      final categoryId = await _resolveCategoryId(draft.categoryId);
      if (categoryId == null) {
        return const ProfileResult.failure(
          ProfileFailure.validation('Geçerli bir hizmet kategorisi seçiniz.'),
        );
      }

      final response = await _supabase
          .from('provider_profiles')
          .upsert(
            _providerDraftToMap(draft, categoryId: categoryId),
            onConflict: 'profile_id',
          )
          .select()
          .single();
      return ProfileResult.success(ProviderProfile.fromJson(response));
    } catch (_) {
      return const ProfileResult.failure(ProfileFailure.unknown());
    }
  }

  Map<String, dynamic> _profileDraftToMap(ProfileDraft draft) {
    return {
      'id': draft.userId,
      'full_name': draft.fullName,
      'phone': draft.phone,
      if (draft.city != null) 'city': draft.city,
      if (draft.district != null) 'district': draft.district,
      'role': draft.role.name,
    };
  }

  Map<String, dynamic> _providerDraftToProfileMap(ProviderProfileDraft draft) {
    return {
      'id': draft.userId,
      'full_name': draft.fullName,
      'phone': draft.phone,
      'city': draft.city,
      'district': draft.district,
      'role': 'provider',
    };
  }

  Map<String, dynamic> _providerDraftToMap(
    ProviderProfileDraft draft, {
    required String categoryId,
  }) {
    return {
      'profile_id': draft.userId,
      'title': draft.title,
      'experience_years': draft.experienceYears,
      if (draft.description != null) 'description': draft.description,
      'category_id': categoryId,
      'working_districts': draft.workingDistricts,
    };
  }

  Future<String?> _resolveCategoryId(String? value) async {
    if (value == null || value.trim().isEmpty) return null;

    final trimmed = value.trim();
    if (RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(trimmed)) {
      return trimmed;
    }

    final response = await _supabase
        .from('categories')
        .select('id')
        .eq('name', trimmed)
        .maybeSingle();
    return response?['id'] as String?;
  }
}
