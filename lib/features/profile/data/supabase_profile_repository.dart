import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/repository_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/utils/phone_number.dart';
import '../domain/corporate_profile.dart';
import '../domain/corporate_profile_draft.dart';
import '../domain/profile.dart';
import '../domain/profile_draft.dart';
import '../domain/profile_failure.dart';
import '../domain/profile_result.dart';
import '../domain/profile_stats.dart';
import '../domain/provider_document.dart';
import '../domain/provider_payment_details.dart';
import '../domain/provider_profile.dart';
import '../domain/provider_profile_draft.dart';
import 'profile_repository.dart';

class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(this._supabase);

  static const _profileColumns =
      'id, phone, email, full_name, avatar_url, role, customer_type, address, '
      'preferred_category_ids, district, city, latitude, longitude, is_active, '
      'is_profile_completed, created_at, updated_at';
  static const _providerProfileColumns =
      'id, profile_id, category_id, title, description, experience_years, '
      'emergency_service, emergency_radius_km, is_verified, '
      'verification_status, verification_note, verified_at, verified_by, '
      'avg_rating, total_jobs, total_reviews, is_available, '
      'working_districts, created_at, updated_at';
  static const _corporateProfileColumns =
      'id, profile_id, company_name, tax_office, tax_number, sector, '
      'authorized_person_name, authorized_person_title, address, district, '
      'city, is_verified, created_at, updated_at';
  static const _providerPaymentDetailsColumns =
      'id, profile_id, provider_profile_id, account_holder_name, iban, '
      'identity_number, tax_number, created_at, updated_at';
  static const _providerDocumentColumns =
      'id, provider_id, document_type_id, document_type, file_url, status, '
      'admin_note, reviewed_by, reviewed_at, created_at, updated_at, '
      'provider_document_types(title)';

  final SupabaseClient _supabase;

  @override
  Future<ProfileResult<Profile?>> getCurrentProfile(String userId) async {
    return _guardProfile(
      'SupabaseProfileRepository.getCurrentProfile',
      () async {
        final response = await _supabase
            .from('profiles')
            .select(_profileColumns)
            .eq('id', userId)
            .maybeSingle();
        return response == null ? null : Profile.fromJson(response);
      },
    );
  }

  @override
  Future<ProfileResult<ProfileStats>> getCustomerProfileStats(
    String userId,
  ) async {
    return _guardProfile(
      'SupabaseProfileRepository.getCustomerProfileStats',
      () async {
        final json = await _supabase.rpc(
          'get_customer_job_stats',
          params: {'customer_id': userId},
        );
        final data = json is Map<String, dynamic> ? json : <String, dynamic>{};
        final total = (data['total'] as num?)?.toInt() ?? 0;
        final completed = (data['completed'] as num?)?.toInt() ?? 0;
        final cancelled = (data['cancelled'] as num?)?.toInt() ?? 0;

        return ProfileStats(
          totalJobs: total,
          completedJobs: completed,
          activeJobs: total - completed - cancelled,
        );
      },
    );
  }

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async {
    return _guardProfile('SupabaseProfileRepository.upsertProfile', () async {
      final response = await _supabase
          .from('profiles')
          .upsert(_profileDraftToMap(draft))
          .select(_profileColumns)
          .single();
      return Profile.fromJson(response);
    });
  }

  @override
  Future<ProfileResult<CorporateProfile?>> getCorporateProfileByUserId(
    String userId,
  ) async {
    return _guardProfile(
      'SupabaseProfileRepository.getCorporateProfileByUserId',
      () async {
        final response = await _supabase
            .from('corporate_profiles')
            .select(_corporateProfileColumns)
            .eq('profile_id', userId)
            .maybeSingle();
        return response == null ? null : CorporateProfile.fromJson(response);
      },
    );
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
            .select(_providerProfileColumns)
            .eq('profile_id', userId)
            .maybeSingle();
        return response == null ? null : ProviderProfile.fromJson(response);
      },
    );
  }

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileById(
    String providerId,
  ) async {
    return _guardProfile(
      'SupabaseProfileRepository.getProviderProfileById',
      () async {
        final response = await _supabase
            .from('provider_profiles')
            .select(_providerProfileColumns)
            .eq('id', providerId)
            .maybeSingle();
        return response == null ? null : ProviderProfile.fromJson(response);
      },
    );
  }

  @override
  Future<ProfileResult<ProviderPaymentDetails?>>
  getProviderPaymentDetailsByUserId(String userId) async {
    return _guardProfile(
      'SupabaseProfileRepository.getProviderPaymentDetailsByUserId',
      () async {
        final response = await _supabase
            .from('provider_payment_details')
            .select(_providerPaymentDetailsColumns)
            .eq('profile_id', userId)
            .maybeSingle();
        return response == null
            ? null
            : ProviderPaymentDetails.fromJson(response);
      },
    );
  }

  @override
  Future<ProfileResult<List<ProviderDocument>>> getProviderDocuments(
    String providerId,
  ) async {
    return _guardProfile(
      'SupabaseProfileRepository.getProviderDocuments',
      () async {
        final response = await _supabase
            .from('provider_documents')
            .select(_providerDocumentColumns)
            .eq('provider_id', providerId)
            .order('created_at', ascending: false);

        return response.map((item) {
          final document = Map<String, dynamic>.from(item);
          final type = document.remove('provider_document_types');
          if (type is Map<String, dynamic>) {
            document['title'] = type['title'];
          }
          return ProviderDocument.fromJson(document);
        }).toList();
      },
    );
  }

  @override
  Future<ProfileResult<List<String>>> getProviderPortfolioImageUrls(
    String providerId,
  ) async {
    return _guardProfile(
      'SupabaseProfileRepository.getProviderPortfolioImageUrls',
      () async {
        final response = await _supabase
            .from('portfolio_items')
            .select('image_url')
            .eq('provider_id', providerId)
            .order('sort_order', ascending: true)
            .limit(3);

        return response
            .map((item) => item['image_url'])
            .whereType<String>()
            .toList();
      },
    );
  }

  @override
  Future<ProfileResult<String?>> getCategoryName(String categoryId) async {
    return _guardProfile('SupabaseProfileRepository.getCategoryName', () async {
      final response = await _supabase
          .from('categories')
          .select('name')
          .eq('id', categoryId)
          .maybeSingle();
      return response?['name'] as String?;
    });
  }

  @override
  Future<ProfileResult<ProviderProfile>> updateProviderAvailability({
    required String providerProfileId,
    required bool isAvailable,
  }) async {
    return _guardProfile(
      'SupabaseProfileRepository.updateProviderAvailability',
      () async {
        final response = await _supabase
            .from('provider_profiles')
            .update({'is_available': isAvailable})
            .eq('id', providerProfileId)
            .select(_providerProfileColumns)
            .single();
        return ProviderProfile.fromJson(response);
      },
    );
  }

  @override
  Future<ProfileResult<CorporateProfile>> upsertCorporateProfile(
    CorporateProfileDraft draft,
  ) async {
    return _guardProfile(
      'SupabaseProfileRepository.upsertCorporateProfile',
      () async {
        final response = await _supabase
            .from('corporate_profiles')
            .upsert(_corporateDraftToMap(draft), onConflict: 'profile_id')
            .select(_corporateProfileColumns)
            .single();
        return CorporateProfile.fromJson(response);
      },
    );
  }

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft, {
    bool isCompleted = true,
  }) async {
    return _guardProfile(
      'SupabaseProfileRepository.upsertProviderProfile',
      () async {
        await _supabase
            .from('profiles')
            .upsert(_providerDraftToProfileMap(draft, isCompleted: isCompleted));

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
            .select(_providerProfileColumns)
            .single();

        if (isCompleted) {
          await _upsertProviderPaymentDetails(
            draft,
            providerProfileId: response['id'] as String,
          );
        }

        return ProviderProfile.fromJson(response);
      },
    );
  }

  @override
  Future<ProfileResult<ProviderDocument>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required String fileUrl,
  }) async {
    return _guardProfile(
      'SupabaseProfileRepository.uploadProviderDocument',
      () async {
        final response = await _supabase.functions.invoke(
          'create-provider-document',
          body: {
            'provider_id': providerId,
            'document_type_id': documentTypeId,
            'file_url': fileUrl,
          },
        );

        final data = Map<String, dynamic>.from(response.data as Map);
        return ProviderDocument.fromJson(data);
      },
    );
  }

  @override
  Future<ProfileResult<void>> addPortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return _guardProfile('SupabaseProfileRepository.addPortfolioItem', () async {
      await _supabase.from('portfolio_items').insert({
        'provider_id': providerId,
        'image_url': imageUrl,
      });
    });
  }

  @override
  Future<ProfileResult<void>> deletePortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return _guardProfile(
      'SupabaseProfileRepository.deletePortfolioItem',
      () async {
        await _supabase
            .from('portfolio_items')
            .delete()
            .eq('provider_id', providerId)
            .eq('image_url', imageUrl);
      },
    );
  }

  @override
  Future<ProfileResult<void>> saveLegalConsents({
    required String userId,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    return _guardProfile(
      'SupabaseProfileRepository.saveLegalConsents',
      () async {
        await _supabase.from('legal_consents').upsert(
          [
            {
              'user_id': userId,
              'consent_type': 'kvkk',
              'accepted': acceptedKvkk,
              'document_version': '1.0',
            },
            {
              'user_id': userId,
              'consent_type': 'user_agreement',
              'accepted': acceptedAgreement,
              'document_version': '1.0',
            },
            {
              'user_id': userId,
              'consent_type': 'marketing',
              'accepted': acceptedMarketing,
              'document_version': '1.0',
            },
          ],
          onConflict: 'user_id,consent_type',
        );
      },
    );
  }

  Map<String, dynamic> _profileDraftToMap(ProfileDraft draft) {
    return {
      'id': draft.userId,
      'full_name': draft.fullName,
      if (draft.phone != null) 'phone': normalizeTurkishMobileNumber(draft.phone!),
      if (draft.email != null) 'email': draft.email!.trim().toLowerCase(),
      if (draft.avatarUrl != null) 'avatar_url': draft.avatarUrl,
      if (draft.city != null) 'city': draft.city,
      if (draft.district != null) 'district': draft.district,
      if (draft.address != null) 'address': draft.address,
      'customer_type': draft.customerType,
      'preferred_category_ids': draft.preferredCategories,
      'is_profile_completed': true,
      'role': draft.role.name,
    };
  }

  Map<String, dynamic> _providerDraftToProfileMap(
    ProviderProfileDraft draft, {
    bool isCompleted = true,
  }) {
    return {
      'id': draft.userId,
      'full_name': draft.fullName,
      if (draft.phone != null) 'phone': normalizeTurkishMobileNumber(draft.phone!),
      if (draft.email != null) 'email': draft.email!.trim().toLowerCase(),
      if (draft.avatarUrl != null) 'avatar_url': draft.avatarUrl,
      if (draft.address != null) 'address': draft.address,
      'city': draft.city,
      'district': draft.district,
      'is_profile_completed': isCompleted,
      'role': 'provider',
    };
  }

  Map<String, dynamic> _corporateDraftToMap(CorporateProfileDraft draft) {
    return {
      'profile_id': draft.userId,
      'company_name': draft.companyName,
      if (draft.taxOffice != null) 'tax_office': draft.taxOffice,
      if (draft.taxNumber != null) 'tax_number': draft.taxNumber,
      if (draft.sector != null) 'sector': draft.sector,
      if (draft.authorizedPersonName != null)
        'authorized_person_name': draft.authorizedPersonName,
      if (draft.authorizedPersonTitle != null)
        'authorized_person_title': draft.authorizedPersonTitle,
      if (draft.address != null) 'address': draft.address,
      if (draft.district != null) 'district': draft.district,
      if (draft.city != null) 'city': draft.city,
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
