import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/repository_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/utils/phone_number.dart';
import '../domain/profile.dart';
import '../domain/profile_draft.dart';
import '../domain/profile_failure.dart';
import '../domain/profile_result.dart';
import '../domain/profile_stats.dart';
import '../domain/provider_document.dart';
import '../domain/provider_payment_details.dart';
import '../domain/provider_profile.dart';
import '../domain/provider_profile_draft.dart';
import '../../provider_portfolio/domain/portfolio_collection.dart';
import '../../provider_portfolio/domain/portfolio_item.dart';
import 'profile_repository.dart';
import 'supabase_provider_profile_repository.dart';

class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(this._supabase);

  static const _profileBaseColumns =
      'id, phone, email, full_name, avatar_url, role, customer_type, address, '
      'preferred_category_ids, district, city, latitude, longitude, '
      'is_active, is_profile_completed, created_at, updated_at';

  final SupabaseClient _supabase;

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
          .select(_profileBaseColumns)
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
      final profile = await _getCustomerReviewStats(userId);

      return ProfileStats(
        totalJobs: total,
        completedJobs: completed,
        activeJobs: total - completed - cancelled,
        avgRating: (profile?['customer_avg_rating'] as num?)?.toDouble() ?? 0,
        totalReviews:
            (profile?['customer_total_reviews'] as num?)?.toInt() ?? 0,
      );
    });
  }

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async {
    return _guardProfile('upsertProfile', () async {
      final response = await _supabase
          .from('profiles')
          .upsert(_profileDraftToMap(draft))
          .select(_profileBaseColumns)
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
  Future<ProfileResult<Profile>> updatePreferredLanguage({
    required String userId,
    required String languageCode,
  }) async {
    return _guardProfile('updatePreferredLanguage', () async {
      try {
        await _supabase
            .from('profiles')
            .update({'preferred_language': languageCode})
            .eq('id', userId);
      } on PostgrestException catch (error) {
        if (!_isMissingPreferredLanguageColumn(error)) rethrow;
      }

      final response = await _supabase
          .from('profiles')
          .select(_profileBaseColumns)
          .eq('id', userId)
          .single();
      return Profile.fromJson(
        response,
      ).copyWith(preferredLanguage: languageCode);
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
      await _supabase.from('legal_consents').upsert([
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
      ], onConflict: 'user_id,consent_type');
    });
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
  Future<ProfileResult<List<PortfolioItem>>> getProviderPortfolioItems(
    String providerId,
  ) {
    return _provider.getPortfolioItems(providerId);
  }

  @override
  Future<ProfileResult<List<PortfolioCollection>>>
  getProviderPortfolioCollections(String providerId) {
    return _provider.getCollections(providerId);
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
  Future<ProfileResult<ProviderProfile>> updateProviderEmergencyService({
    required String providerProfileId,
    required bool emergencyService,
  }) {
    return _provider.updateEmergencyService(
      providerProfileId: providerProfileId,
      emergencyService: emergencyService,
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

  bool _isMissingPreferredLanguageColumn(PostgrestException error) {
    final normalized =
        '${error.message} ${error.details ?? ''} ${error.hint ?? ''}'
            .toLowerCase();
    return (error.code == '42703' ||
            error.code == 'PGRST204' ||
            normalized.contains('42703')) &&
        normalized.contains('preferred_language');
  }

  Map<String, dynamic> _profileDraftToMap(ProfileDraft draft) {
    return {
      'id': draft.userId,
      'full_name': draft.fullName,
      if (draft.phone != null)
        'phone': normalizeTurkishMobileNumber(draft.phone!),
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

  Future<Map<String, dynamic>?> _getCustomerReviewStats(String userId) async {
    try {
      return await _supabase
          .from('profiles')
          .select('customer_avg_rating, customer_total_reviews')
          .eq('id', userId)
          .maybeSingle();
    } on PostgrestException catch (error) {
      if (error.code == '42703') {
        return null;
      }
      rethrow;
    }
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
