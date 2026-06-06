import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/repository_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/utils/phone_number.dart';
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
    return _guardProfile(
      'SupabaseProfileRepository.getCurrentProfile',
      () async {
        final response = await _supabase
            .from('profiles')
            .select()
            .eq('id', userId)
            .maybeSingle();
        return response == null ? null : Profile.fromJson(response);
      },
    );
  }

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async {
    return _guardProfile('SupabaseProfileRepository.upsertProfile', () async {
      final response = await _supabase
          .from('profiles')
          .upsert(_profileDraftToMap(draft))
          .select()
          .single();
      return Profile.fromJson(response);
    });
  }

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileByUserId(
    String userId,
  ) async {
    return _guardProfile(
      'SupabaseProfileRepository.getProviderProfileByUserId',
      () async {
        final response = await _supabase
            .from('provider_profiles')
            .select()
            .eq('profile_id', userId)
            .maybeSingle();
        return response == null ? null : ProviderProfile.fromJson(response);
      },
    );
  }

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft,
  ) async {
    return _guardProfile(
      'SupabaseProfileRepository.upsertProviderProfile',
      () async {
        await _supabase
            .from('profiles')
            .upsert(_providerDraftToProfileMap(draft))
            .select()
            .single();

        final categoryId = await _resolveCategoryId(draft.categoryId);
        if (categoryId == null) {
          throw const RepositoryException(
            RepositoryFailureType.validation,
            'Geçerli bir hizmet kategorisi seçiniz.',
            code: 'invalid_category',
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

        return ProviderProfile.fromJson(response);
      },
    );
  }

  Map<String, dynamic> _profileDraftToMap(ProfileDraft draft) {
    return {
      'id': draft.userId,
      'full_name': draft.fullName,
      'phone': normalizeTurkishMobileNumber(draft.phone),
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
      'phone': normalizeTurkishMobileNumber(draft.phone),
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
      'verification_status': 'pending',
      'is_verified': false,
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

    final slugResponse = await _supabase
        .from('categories')
        .select('id')
        .eq('slug', trimmed)
        .maybeSingle();
    if (slugResponse != null) return slugResponse['id'] as String?;

    final nameResponse = await _supabase
        .from('categories')
        .select('id')
        .eq('name', trimmed)
        .maybeSingle();
    return nameResponse?['id'] as String?;
  }

  Future<ProfileResult<T>> _guardProfile<T>(
    String context,
    Future<T> Function() operation,
  ) async {
    try {
      final data = await SupabaseErrorMapper.guard(context, operation);
      return ProfileResult.success(data);
    } on RepositoryException catch (error) {
      return ProfileResult.failure(
        profileFailureFromRepositoryException(error),
      );
    }
  }
}

ProfileFailure profileFailureFromRepositoryException(
  RepositoryException error,
) {
  return switch (error.type) {
    RepositoryFailureType.network => const ProfileFailure.network(),
    RepositoryFailureType.validation => ProfileFailure.validation(
      error.message,
    ),
    RepositoryFailureType.database => ProfileFailure.database(error.message),
    RepositoryFailureType.permission => ProfileFailure.database(error.message),
    RepositoryFailureType.notFound => ProfileFailure.database(error.message),
    RepositoryFailureType.unknown => const ProfileFailure.unknown(),
  };
}
