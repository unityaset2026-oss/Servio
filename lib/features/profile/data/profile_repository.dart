import '../domain/profile.dart';
import '../domain/profile_draft.dart';
import '../domain/profile_result.dart';
import '../domain/profile_stats.dart';
import '../domain/provider_document.dart';
import '../domain/provider_payment_details.dart';
import '../domain/provider_profile.dart';
import '../domain/provider_profile_draft.dart';
import '../../provider_portfolio/domain/portfolio_collection.dart';
import '../../provider_portfolio/domain/portfolio_item.dart';

abstract class ProfileRepository {
  Future<ProfileResult<Profile?>> getCurrentProfile(String userId);
  Future<ProfileResult<ProfileStats>> getCustomerProfileStats(String userId);
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft);
  Future<ProfileResult<ProviderProfile?>> getProviderProfileByUserId(
    String userId,
  );
  Future<ProfileResult<ProviderProfile?>> getProviderProfileById(
    String providerId,
  );
  Future<ProfileResult<ProviderPaymentDetails?>>
  getProviderPaymentDetailsByUserId(String userId);
  Future<ProfileResult<List<ProviderDocument>>> getProviderDocuments(
    String providerId,
  );
  Future<ProfileResult<List<PortfolioItem>>> getProviderPortfolioItems(
    String providerId,
  );
  Future<ProfileResult<List<PortfolioCollection>>>
  getProviderPortfolioCollections(String providerId);
  Future<ProfileResult<String?>> getCategoryName(String categoryId);
  Future<ProfileResult<ProviderProfile>> updateProviderAvailability({
    required String providerProfileId,
    required bool isAvailable,
  });
  Future<ProfileResult<ProviderProfile>> updateProviderEmergencyService({
    required String providerProfileId,
    required bool emergencyService,
  });
  Future<ProfileResult<Profile>> updatePreferredLanguage({
    required String userId,
    required String languageCode,
  });
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft, {
    bool isCompleted = true,
  });
  Future<ProfileResult<ProviderDocument>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required String fileUrl,
  });
  Future<ProfileResult<void>> addPortfolioItem({
    required String providerId,
    required String imageUrl,
  });
  Future<ProfileResult<void>> deletePortfolioItem({
    required String providerId,
    required String imageUrl,
  });
  Future<ProfileResult<void>> saveLegalConsents({
    required String userId,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  });
}
