import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/repository_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/utils/phone_number.dart';
import '../domain/profile_failure.dart';
import '../domain/profile_result.dart';
import '../domain/provider_document.dart';
import '../domain/provider_payment_details.dart';
import '../../provider_portfolio/domain/portfolio_collection.dart';
import '../../provider_portfolio/domain/portfolio_item.dart';
import '../domain/provider_profile.dart';
import '../domain/provider_profile_draft.dart';

class SupabaseProviderProfileRepository {
  const SupabaseProviderProfileRepository(this._supabase);

  static const _profileColumns =
      'id, profile_id, category_id, title, description, experience_years, '
      'emergency_service, emergency_radius_km, is_verified, '
      'verification_status, verification_note, verified_at, verified_by, '
      'avg_rating, total_jobs, total_reviews, is_available, '
      'working_districts, created_at, updated_at';
  static const _paymentDetailsColumns =
      'id, profile_id, provider_profile_id, account_holder_name, iban, '
      'identity_number, tax_number, created_at, updated_at';
  static const _documentColumns =
      'id, provider_id, document_type_id, document_type, file_url, status, '
      'admin_note, reviewed_by, reviewed_at, created_at, updated_at, '
      'provider_document_types(title)';

  final SupabaseClient _supabase;

  Future<ProfileResult<ProviderProfile?>> getByUserId(String userId) async {
    return _guard('getProviderProfileByUserId', () async {
      final response = await _supabase
          .from('provider_profiles')
          .select(_profileColumns)
          .eq('profile_id', userId)
          .maybeSingle();
      return response == null ? null : ProviderProfile.fromJson(response);
    });
  }

  Future<ProfileResult<ProviderProfile?>> getById(String providerId) async {
    return _guard('getProviderProfileById', () async {
      final response = await _supabase
          .from('provider_profiles')
          .select(_profileColumns)
          .eq('id', providerId)
          .maybeSingle();
      return response == null ? null : ProviderProfile.fromJson(response);
    });
  }

  Future<ProfileResult<ProviderPaymentDetails?>> getPaymentDetailsByUserId(
    String userId,
  ) async {
    return _guard('getProviderPaymentDetailsByUserId', () async {
      final response = await _supabase
          .from('provider_payment_details')
          .select(_paymentDetailsColumns)
          .eq('profile_id', userId)
          .maybeSingle();
      return response == null
          ? null
          : ProviderPaymentDetails.fromJson(response);
    });
  }

  Future<ProfileResult<List<ProviderDocument>>> getDocuments(
    String providerId,
  ) async {
    return _guard('getProviderDocuments', () async {
      final response = await _supabase
          .from('provider_documents')
          .select(_documentColumns)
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
    });
  }

  Future<ProfileResult<List<PortfolioCollection>>> getCollections(
    String providerId,
  ) async {
    return _guard('getProviderPortfolioCollections', () async {
      final response = await _supabase
          .from('portfolio_collections')
          .select('id, provider_id, title, description, sort_order, created_at')
          .eq('provider_id', providerId)
          .order('sort_order', ascending: true);

      return response.map(PortfolioCollection.fromJson).toList();
    });
  }

  Future<ProfileResult<List<PortfolioItem>>> getPortfolioItems(
    String providerId,
  ) async {
    return _guard('getProviderPortfolioItems', () async {
      final response = await _supabase
          .from('portfolio_items')
          .select(
            'id, provider_id, image_url, collection_id, title, description, sort_order, created_at',
          )
          .eq('provider_id', providerId)
          .order('sort_order', ascending: true);

      return response.map(PortfolioItem.fromJson).toList();
    });
  }

  Future<ProfileResult<ProviderProfile>> updateAvailability({
    required String providerProfileId,
    required bool isAvailable,
  }) async {
    return _guard('updateProviderAvailability', () async {
      final response = await _supabase
          .from('provider_profiles')
          .update({'is_available': isAvailable})
          .eq('id', providerProfileId)
          .select(_profileColumns)
          .single();
      return ProviderProfile.fromJson(response);
    });
  }

  Future<ProfileResult<ProviderProfile>> updateEmergencyService({
    required String providerProfileId,
    required bool emergencyService,
  }) async {
    return _guard('updateEmergencyService', () async {
      final response = await _supabase
          .from('provider_profiles')
          .update({'emergency_service': emergencyService})
          .eq('id', providerProfileId)
          .select(_profileColumns)
          .single();
      return ProviderProfile.fromJson(response);
    });
  }

  Future<ProfileResult<ProviderProfile>> upsertProfile(
    ProviderProfileDraft draft, {
    bool isCompleted = true,
  }) async {
    return _guard('upsertProviderProfile', () async {
      await _supabase
          .from('profiles')
          .upsert(_draftToProfileMap(draft, isCompleted: isCompleted));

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
            _draftToMap(draft, categoryId: categoryId),
            onConflict: 'profile_id',
          )
          .select(_profileColumns)
          .single();

      if (isCompleted) {
        await _upsertPaymentDetails(
          draft,
          providerProfileId: response['id'] as String,
        );
      }

      return ProviderProfile.fromJson(response);
    });
  }

  Future<ProfileResult<ProviderDocument>> uploadDocument({
    required String providerId,
    required String documentTypeId,
    required String fileUrl,
  }) async {
    return _guard('uploadProviderDocument', () async {
      final response = await _supabase.functions.invoke(
        'create-provider-document',
        body: {
          'provider_id': providerId,
          'document_type_id': documentTypeId,
          'file_url': fileUrl,
        },
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      if (response.status != 200) {
        throw RepositoryException(
          RepositoryFailureType.validation,
          (data['error'] as String?) ?? 'Belge yükleme tamamlanamadı.',
        );
      }

      return ProviderDocument.fromJson(data);
    });
  }

  Future<ProfileResult<void>> addPortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return _guard('addPortfolioItem', () async {
      await _supabase.from('portfolio_items').insert({
        'provider_id': providerId,
        'image_url': imageUrl,
      });
    });
  }

  Future<ProfileResult<void>> deletePortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return _guard('deletePortfolioItem', () async {
      await _supabase
          .from('portfolio_items')
          .delete()
          .eq('provider_id', providerId)
          .eq('image_url', imageUrl);
    });
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _draftToProfileMap(
    ProviderProfileDraft draft, {
    bool isCompleted = true,
  }) {
    return {
      'id': draft.userId,
      'full_name': draft.fullName,
      if (draft.phone != null)
        'phone': normalizeTurkishMobileNumber(draft.phone!),
      if (draft.email != null) 'email': draft.email!.trim().toLowerCase(),
      if (draft.avatarUrl != null) 'avatar_url': draft.avatarUrl,
      if (draft.address != null) 'address': draft.address,
      'city': draft.city,
      'district': draft.district,
      'is_profile_completed': isCompleted,
      'role': 'provider',
    };
  }

  Map<String, dynamic> _draftToMap(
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

  Future<void> _upsertPaymentDetails(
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

  Future<ProfileResult<T>> _guard<T>(
    String operation,
    Future<T> Function() fn,
  ) async {
    try {
      final data = await SupabaseErrorMapper.guard(
        'SupabaseProviderProfileRepository.$operation',
        fn,
      );
      return ProfileResult.success(data);
    } on RepositoryException catch (error) {
      return ProfileResult.failure(_failureFromException(error));
    }
  }

  static ProfileFailure _failureFromException(RepositoryException error) {
    return switch (error.type) {
      RepositoryFailureType.network => const ProfileFailure.network(),
      RepositoryFailureType.validation => ProfileFailure.validation(
        error.message,
      ),
      RepositoryFailureType.database => ProfileFailure.database(error.message),
      RepositoryFailureType.permission => ProfileFailure.database(
        error.message,
      ),
      RepositoryFailureType.notFound => ProfileFailure.database(error.message),
      RepositoryFailureType.unknown => const ProfileFailure.unknown(),
    };
  }
}
