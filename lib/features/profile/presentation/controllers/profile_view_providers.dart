import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../auth/domain/user_role.dart';
import '../../domain/profile.dart';
import '../../domain/profile_failure.dart';
import '../../domain/profile_result.dart';
import '../../domain/profile_stats.dart';
import '../../domain/provider_document.dart';
import '../../domain/provider_payment_details.dart';
import '../../domain/provider_profile.dart';
import '../../../provider_portfolio/domain/portfolio_collection.dart';
import '../../../provider_portfolio/domain/portfolio_item.dart';
import 'profile_providers.dart';

class ProfileViewState {
  const ProfileViewState({
    this.profile,
    this.providerProfile,
    this.customerStats = const ProfileStats(),
    this.providerPaymentDetails,
    this.providerDocuments = const <ProviderDocument>[],
    this.providerPortfolioCollections = const <PortfolioCollection>[],
    this.providerPortfolioItems = const <PortfolioItem>[],
    this.categoryName,
    this.isLoading = false,
    this.failure,
  });

  final Profile? profile;
  final ProviderProfile? providerProfile;
  final ProfileStats customerStats;
  final ProviderPaymentDetails? providerPaymentDetails;
  final List<ProviderDocument> providerDocuments;
  final List<PortfolioCollection> providerPortfolioCollections;
  final List<PortfolioItem> providerPortfolioItems;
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

  final profileKey = '${CachePolicy.prefixProfile}:$userId';
  Profile? profile;
  final profileCached = await HiveCacheStore.read<Profile>(
    key: profileKey,
    fromJson: Profile.fromJson,
    ttl: CachePolicy.ttlProfile,
  );
  if (profileCached != null && !profileCached.isExpired(CachePolicy.ttlProfile)) {
    profile = profileCached.data;
  }

  if (profile == null) {
    final profileResult = await repository.getCurrentProfile(userId);
    profile = profileResult.when(success: (data) => data, failure: (_) => null);
    if (profile != null) {
      await HiveCacheStore.write(
        key: profileKey,
        toJson: (p) => p.toJson(),
        data: profile,
      );
    }
  }

  if (profile == null) {
    return const ProfileViewState(isLoading: false);
  }

  if (profile.role != UserRole.provider) {
    final statsResult = await repository.getCustomerProfileStats(userId);

    final customerStats = statsResult.when(
      success: (data) => data,
      failure: (_) => const ProfileStats(),
    );

    return ProfileViewState(
      profile: profile,
      customerStats: customerStats,
      isLoading: false,
    );
  }

  final providerProfileKey = '${CachePolicy.prefixProviderProfile}:$userId';
  ProviderProfile? providerProfile;
  final ppCached = await HiveCacheStore.read<ProviderProfile>(
    key: providerProfileKey,
    fromJson: ProviderProfile.fromJson,
    ttl: CachePolicy.ttlProviderProfile,
  );
  if (ppCached != null &&
      !ppCached.isExpired(CachePolicy.ttlProviderProfile)) {
    providerProfile = ppCached.data;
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

  if (providerProfile == null) {
    final ppResult = results[1] as ProfileResult<ProviderProfile?>;
    providerProfile = ppResult.when(
      success: (data) => data,
      failure: (_) => null,
    );
    if (providerProfile != null) {
      await HiveCacheStore.write(
        key: providerProfileKey,
        toJson: (pp) => pp.toJson(),
        data: providerProfile,
      );
    }
  }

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
    repository.getProviderPortfolioItems(providerProfile.id),
    repository.getProviderPortfolioCollections(providerProfile.id),
    repository.getCategoryName(providerProfile.categoryId),
  ]);

  final providerDocuments =
      (detailResults[0] as ProfileResult<List<ProviderDocument>>).when(
        success: (data) => data,
        failure: (_) => const <ProviderDocument>[],
      );

  final portfolioItems = (detailResults[1] as ProfileResult<List<PortfolioItem>>)
      .when(success: (data) => data, failure: (_) => const <PortfolioItem>[]);

  final portfolioCollections =
      (detailResults[2] as ProfileResult<List<PortfolioCollection>>).when(
        success: (data) => data,
        failure: (_) => const <PortfolioCollection>[],
      );

  final categoryName = (detailResults[3] as ProfileResult<String?>).when(
    success: (data) => data,
    failure: (_) => null,
  );

  return ProfileViewState(
    profile: profile,
    providerProfile: providerProfile,
    customerStats: customerStats,
    providerPaymentDetails: paymentDetails,
    providerDocuments: providerDocuments,
    providerPortfolioCollections: portfolioCollections,
    providerPortfolioItems: portfolioItems,
    categoryName: categoryName,
    isLoading: false,
  );
});
