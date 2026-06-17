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

class NotConfiguredProfileRepository implements ProfileRepository {
  const NotConfiguredProfileRepository();

  @override
  Future<ProfileResult<Profile?>> getCurrentProfile(String userId) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProfileStats>> getCustomerProfileStats(
    String userId,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<CorporateProfile?>> getCorporateProfileByUserId(
    String userId,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileByUserId(
    String userId,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileById(
    String providerId,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProviderPaymentDetails?>>
  getProviderPaymentDetailsByUserId(String userId) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<List<ProviderDocument>>> getProviderDocuments(
    String providerId,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<List<String>>> getProviderPortfolioImageUrls(
    String providerId,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<String?>> getCategoryName(String categoryId) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProviderProfile>> updateProviderAvailability({
    required String providerProfileId,
    required bool isAvailable,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft, {
    bool isCompleted = true,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<CorporateProfile>> upsertCorporateProfile(
    CorporateProfileDraft draft,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProviderDocument>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required String fileUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> addPortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> deletePortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> saveLegalConsents({
    required String userId,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }
}
