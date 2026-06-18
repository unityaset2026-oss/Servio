import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/repository_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/corporate_profile.dart';
import '../domain/corporate_profile_draft.dart';
import '../domain/profile_failure.dart';
import '../domain/profile_result.dart';

class SupabaseCorporateProfileRepository {
  const SupabaseCorporateProfileRepository(this._supabase);

  static const _columns =
      'id, profile_id, company_name, tax_office, tax_number, sector, '
      'authorized_person_name, authorized_person_title, address, district, '
      'city, is_verified, created_at, updated_at';

  final SupabaseClient _supabase;

  Future<ProfileResult<CorporateProfile?>> getByUserId(String userId) async {
    return _guard('getCorporateProfileByUserId', () async {
      final response = await _supabase
          .from('corporate_profiles')
          .select(_columns)
          .eq('profile_id', userId)
          .maybeSingle();
      return response == null ? null : CorporateProfile.fromJson(response);
    });
  }

  Future<ProfileResult<CorporateProfile>> upsert(
    CorporateProfileDraft draft,
  ) async {
    return _guard('upsertCorporateProfile', () async {
      final response = await _supabase
          .from('corporate_profiles')
          .upsert(_draftToMap(draft), onConflict: 'profile_id')
          .select(_columns)
          .single();
      return CorporateProfile.fromJson(response);
    });
  }

  Map<String, dynamic> _draftToMap(CorporateProfileDraft draft) {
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

  Future<ProfileResult<T>> _guard<T>(
    String operation,
    Future<T> Function() fn,
  ) async {
    try {
      final data = await SupabaseErrorMapper.guard(
        'SupabaseCorporateProfileRepository.$operation',
        fn,
      );
      return ProfileResult.success(data);
    } on RepositoryException catch (error) {
      return ProfileResult.failure(
        _failureFromException(error),
      );
    }
  }

  static ProfileFailure _failureFromException(RepositoryException error) {
    return switch (error.type) {
      RepositoryFailureType.network => const ProfileFailure.network(),
      RepositoryFailureType.validation => ProfileFailure.validation(
        error.message,
      ),
      RepositoryFailureType.database => ProfileFailure.database(error.message),
      RepositoryFailureType.permission =>
        ProfileFailure.database(error.message),
      RepositoryFailureType.notFound => ProfileFailure.database(error.message),
      RepositoryFailureType.unknown => const ProfileFailure.unknown(),
    };
  }
}
