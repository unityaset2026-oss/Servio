import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/user_role.dart';
import '../../domain/corporate_profile.dart';
import '../../domain/profile.dart';
import '../../domain/profile_failure.dart';
import '../../domain/profile_result.dart';
import '../../domain/profile_stats.dart';
import '../../domain/provider_document.dart';
import '../../domain/provider_payment_details.dart';
import '../../domain/provider_profile.dart';
import 'profile_providers.dart';

class ProfileViewState {
  const ProfileViewState({
    this.profile,
    this.providerProfile,
    this.corporateProfile,
    this.customerStats = const ProfileStats(),
    this.providerPaymentDetails,
    this.providerDocuments = const <ProviderDocument>[],
    this.providerPortfolioImageUrls = const <String>[],
    this.categoryName,
    this.isLoading = false,
    this.failure,
  });

  final Profile? profile;
  final ProviderProfile? providerProfile;
  final CorporateProfile? corporateProfile;
  final ProfileStats customerStats;
  final ProviderPaymentDetails? providerPaymentDetails;
  final List<ProviderDocument> providerDocuments;
  final List<String> providerPortfolioImageUrls;
  final String? categoryName;
  final bool isLoading;
  final ProfileFailure? failure;
}

final providerProfileByIdProvider =
    FutureProvider.family<ProviderProfile?, String>((ref, providerId) async {
      final repository = ref.watch(profileRepositoryProvider);
      final result = await repository.getProviderProfileById(providerId);
      return result.when(success: (data) => data, failure: (_) => null);
    });

final profileViewProvider = FutureProvider.family<ProfileViewState, String>((
  ref,
  userId,
) async {
  final repository = ref.watch(profileRepositoryProvider);

  final profileResult = await repository.getCurrentProfile(userId);
  final profile = profileResult.when(
    success: (data) => data,
    failure: (failure) => null,
  );

  if (profile == null) {
    return const ProfileViewState(isLoading: false);
  }

  if (profile.role != UserRole.provider) {
    final results = await Future.wait([
      repository.getCustomerProfileStats(userId),
      if (profile.customerType == 'corporate')
        repository.getCorporateProfileByUserId(userId),
    ]);

    final customerStats = (results[0] as ProfileResult<ProfileStats>).when(
      success: (data) => data,
      failure: (_) => const ProfileStats(),
    );

    final corporateProfile =
        results.length > 1 && profile.customerType == 'corporate'
        ? (results[1] as ProfileResult<CorporateProfile?>).when(
            success: (data) => data,
            failure: (_) => null,
          )
        : null;

    return ProfileViewState(
      profile: profile,
      corporateProfile: corporateProfile,
      customerStats: customerStats,
      isLoading: false,
    );
  }

  final results = await Future.wait([
    repository.getCustomerProfileStats(userId),
    repository.getProviderProfileByUserId(userId),
    repository.getProviderPaymentDetailsByUserId(userId),
  ]);

  final customerStats = (results[0] as ProfileResult<ProfileStats>).when(
    success: (data) => data,
    failure: (_) => const ProfileStats(),
  );

  final providerProfile = (results[1] as ProfileResult<ProviderProfile?>).when(
    success: (data) => data,
    failure: (_) => null,
  );

  final paymentDetails = (results[2] as ProfileResult<ProviderPaymentDetails?>)
      .when(success: (data) => data, failure: (_) => null);

  if (providerProfile == null) {
    return ProfileViewState(
      profile: profile,
      customerStats: customerStats,
      providerPaymentDetails: paymentDetails,
      isLoading: false,
    );
  }

  final detailResults = await Future.wait([
    repository.getProviderDocuments(providerProfile.id),
    repository.getProviderPortfolioImageUrls(providerProfile.id),
    repository.getCategoryName(providerProfile.categoryId),
  ]);

  final providerDocuments =
      (detailResults[0] as ProfileResult<List<ProviderDocument>>).when(
        success: (data) => data,
        failure: (_) => const <ProviderDocument>[],
      );

  final portfolioImageUrls = (detailResults[1] as ProfileResult<List<String>>)
      .when(success: (data) => data, failure: (_) => const <String>[]);

  final categoryName = (detailResults[2] as ProfileResult<String?>).when(
    success: (data) => data,
    failure: (_) => null,
  );

  return ProfileViewState(
    profile: profile,
    providerProfile: providerProfile,
    customerStats: customerStats,
    providerPaymentDetails: paymentDetails,
    providerDocuments: providerDocuments,
    providerPortfolioImageUrls: portfolioImageUrls,
    categoryName: categoryName,
    isLoading: false,
  );
});
