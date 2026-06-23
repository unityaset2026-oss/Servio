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
import 'supabase_corporate_profile_repository.dart';
import 'supabase_provider_profile_repository.dart';

class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(this._supabase);

  static const _profileColumns =
      'id, phone, email, full_name, avatar_url, role, customer_type, address, '
      'preferred_category_ids, district, city, latitude, longitude, is_active, '
      'is_profile_completed, created_at, updated_at';

  final SupabaseClient _supabase;

  SupabaseCorporateProfileRepository get _corporate =>
      SupabaseCorporateProfileRepository(_supabase);
  SupabaseProviderProfileRepository get _provider =>
      SupabaseProviderProfileRepository(_supabase);

  // ---------------------------------------------------------------------------
  // Core profile
  // ---------------------------------------------------------------------------

  @override
  Future<ProfileResult<Profile?>> getCurrentProfile(String userId) async {
    return _guardProfile('getCurrentProfile', () async {
      final response = await _supabase
          .from('profiles')
          .select(_profileColumns)
          .eq('id', userId)
          .maybeSingle();
      return response == null ? null : Profile.fromJson(response);
    });
  }

  @override
  Future<ProfileResult<ProfileStats>> getCustomerProfileStats(
    String userId,
  ) async {
    return _guardProfile('getCustomerProfileStats', () async {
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
    });
  }

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async {
    return _guardProfile('upsertProfile', () async {
      final response = await _supabase
          .from('profiles')
          .upsert(_profileDraftToMap(draft))
          .select(_profileColumns)
          .single();
      return Profile.fromJson(response);
    });
  }

  @override
  Future<ProfileResult<String?>> getCategoryName(String categoryId) async {
    return _guardProfile('getCategoryName', () async {
      final response = await _supabase
          .from('categories')
          .select('name')
          .eq('id', categoryId)
          .maybeSingle();
      return response?['name'] as String?;
    });
  }

  @override
  Future<ProfileResult<void>> saveLegalConsents({
    required String userId,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    return _guardProfile('saveLegalConsents', () async {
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
    });
  }

  // ---------------------------------------------------------------------------
  // Corporate profile — delegated
  // ---------------------------------------------------------------------------

  @override
  Future<ProfileResult<CorporateProfile?>> getCorporateProfileByUserId(
    String userId,
  ) {
    return _corporate.getByUserId(userId);
  }

  @override
  Future<ProfileResult<CorporateProfile>> upsertCorporateProfile(
    CorporateProfileDraft draft,
  ) {
    return _corporate.upsert(draft);
  }

  // ---------------------------------------------------------------------------
  // Provider profile — delegated
  // ---------------------------------------------------------------------------

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileByUserId(
    String userId,
  ) {
    return _provider.getByUserId(userId);
  }

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileById(
    String providerId,
  ) {
    return _provider.getById(providerId);
  }

  @override
  Future<ProfileResult<ProviderPaymentDetails?>>
  getProviderPaymentDetailsByUserId(String userId) {
    return _provider.getPaymentDetailsByUserId(userId);
  }

  @override
  Future<ProfileResult<List<ProviderDocument>>> getProviderDocuments(
    String providerId,
  ) {
    return _provider.getDocuments(providerId);
  }

  @override
  Future<ProfileResult<List<String>>> getProviderPortfolioImageUrls(
    String providerId,
  ) {
    return _provider.getPortfolioImageUrls(providerId);
  }

  @override
  Future<ProfileResult<ProviderProfile>> updateProviderAvailability({
    required String providerProfileId,
    required bool isAvailable,
  }) {
    return _provider.updateAvailability(
      providerProfileId: providerProfileId,
      isAvailable: isAvailable,
    );
  }

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft, {
    bool isCompleted = true,
  }) {
    return _provider.upsertProfile(draft, isCompleted: isCompleted);
  }

  @override
  Future<ProfileResult<ProviderDocument>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required String fileUrl,
  }) {
    return _provider.uploadDocument(
      providerId: providerId,
      documentTypeId: documentTypeId,
      fileUrl: fileUrl,
    );
  }

  @override
  Future<ProfileResult<void>> addPortfolioItem({
    required String providerId,
    required String imageUrl,
  }) {
    return _provider.addPortfolioItem(
      providerId: providerId,
      imageUrl: imageUrl,
    );
  }

  @override
  Future<ProfileResult<void>> deletePortfolioItem({
    required String providerId,
    required String imageUrl,
  }) {
    return _provider.deletePortfolioItem(
      providerId: providerId,
      imageUrl: imageUrl,
    );
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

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
      if (draft.latitude != null) 'latitude': draft.latitude,
      if (draft.longitude != null) 'longitude': draft.longitude,
      'customer_type': draft.customerType,
      'preferred_category_ids': draft.preferredCategories,
      'is_profile_completed': true,
      'role': draft.role.name,
    };
  }

  Future<ProfileResult<T>> _guardProfile<T>(
    String operation,
    Future<T> Function() fn,
  ) async {
    try {
      final data = await SupabaseErrorMapper.guard(
        'SupabaseProfileRepository.$operation',
        fn,
      );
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
