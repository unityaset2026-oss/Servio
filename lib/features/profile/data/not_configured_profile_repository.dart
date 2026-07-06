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
  Future<ProfileResult<List<PortfolioItem>>> getProviderPortfolioItems(
    String providerId,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<List<PortfolioCollection>>>
  getProviderPortfolioCollections(String providerId) async {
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
  Future<ProfileResult<ProviderProfile>> updateProviderEmergencyService({
    required String providerProfileId,
    required bool emergencyService,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<Profile>> updatePreferredLanguage({
    required String userId,
    required String languageCode,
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
