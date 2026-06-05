import 'package:flutter/foundation.dart';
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
    } on PostgrestException catch (error) {
      return ProfileResult.failure(_mapPostgrestFailure(error));
    } catch (error, stackTrace) {
      _logUnexpectedError(error, stackTrace);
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
    } on PostgrestException catch (error) {
      return ProfileResult.failure(_mapPostgrestFailure(error));
    } catch (error, stackTrace) {
      _logUnexpectedError(error, stackTrace);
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
    } on PostgrestException catch (error) {
      return ProfileResult.failure(_mapPostgrestFailure(error));
    } catch (error, stackTrace) {
      _logUnexpectedError(error, stackTrace);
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

      await _upsertProviderPaymentDetails(
        draft,
        providerProfileId: response['id'] as String,
      );

      return ProfileResult.success(ProviderProfile.fromJson(response));
    } on PostgrestException catch (error) {
      return ProfileResult.failure(_mapPostgrestFailure(error));
    } catch (error, stackTrace) {
      _logUnexpectedError(error, stackTrace);
      return const ProfileResult.failure(ProfileFailure.unknown());
    }
  }

  Map<String, dynamic> _profileDraftToMap(ProfileDraft draft) {
    return {
      'id': draft.userId,
      'full_name': draft.fullName,
      'phone': draft.phone,
      if (draft.email != null) 'email': draft.email!.trim().toLowerCase(),
      if (draft.city != null) 'city': draft.city,
      if (draft.district != null) 'district': draft.district,
      if (draft.address != null) 'address': draft.address,
      'customer_type': draft.customerType,
      'preferred_category_ids': draft.preferredCategories,
      'is_profile_completed': true,
      'role': draft.role.name,
    };
  }

  Map<String, dynamic> _providerDraftToProfileMap(ProviderProfileDraft draft) {
    return {
      'id': draft.userId,
      'full_name': draft.fullName,
      'phone': draft.phone,
      if (draft.email != null) 'email': draft.email!.trim().toLowerCase(),
      if (draft.address != null) 'address': draft.address,
      'city': draft.city,
      'district': draft.district,
      'is_profile_completed': true,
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
      'emergency_service': draft.emergencyService,
      if (draft.emergencyRadius != null)
        'emergency_radius_km': draft.emergencyRadius,
    };
  }

  Future<void> _upsertProviderPaymentDetails(
    ProviderProfileDraft draft, {
    required String providerProfileId,
  }) async {
    if (!_hasPaymentDetails(draft)) return;

    await _supabase.from('provider_payment_details').upsert({
      'profile_id': draft.userId,
      'provider_profile_id': providerProfileId,
      if (_isNotBlank(draft.accountHolderName))
        'account_holder_name': draft.accountHolderName!.trim(),
      if (_isNotBlank(draft.iban)) 'iban': draft.iban!.trim(),
      if (_isNotBlank(draft.tckn)) ..._identityOrTaxNumber(draft.tckn!.trim()),
    }, onConflict: 'profile_id');
  }

  bool _hasPaymentDetails(ProviderProfileDraft draft) {
    return _isNotBlank(draft.accountHolderName) ||
        _isNotBlank(draft.iban) ||
        _isNotBlank(draft.tckn);
  }

  bool _isNotBlank(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  Map<String, dynamic> _identityOrTaxNumber(String value) {
    return value.length == 10
        ? {'tax_number': value}
        : {'identity_number': value};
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

  ProfileFailure _mapPostgrestFailure(PostgrestException error) {
    debugPrint(
      'Supabase profile error: ${error.message}'
      '${error.details == null ? '' : ' | ${error.details}'}',
    );
    return ProfileFailure.database('Profil kaydedilemedi: ${error.message}');
  }

  void _logUnexpectedError(Object error, StackTrace stackTrace) {
    debugPrint('Unexpected profile error: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}
