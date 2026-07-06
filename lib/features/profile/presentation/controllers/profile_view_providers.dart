import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../auth/domain/user_role.dart';
import '../../../provider_portfolio/domain/portfolio_collection.dart';
import '../../../provider_portfolio/domain/portfolio_item.dart';
import '../../../reviews/domain/review.dart';
import '../../../reviews/presentation/controllers/review_providers.dart';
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

class PublicProviderProfileState {
  const PublicProviderProfileState({
    this.profile,
    this.fullName,
    this.phone,
    this.city,
    this.district,
    this.avatarUrl,
    this.categoryName,
    this.collections = const [],
    this.portfolioItems = const [],
    this.reviews = const [],
  });

  final ProviderProfile? profile;
  final String? fullName;
  final String? phone;
  final String? city;
  final String? district;
  final String? avatarUrl;
  final String? categoryName;
  final List<PortfolioCollection> collections;
  final List<PortfolioItem> portfolioItems;
  final List<Review> reviews;

  Map<String, List<PortfolioItem>> get itemsByCollection {
    final map = <String, List<PortfolioItem>>{};
    for (final item in portfolioItems) {
      if (item.collectionId != null) {
        map.putIfAbsent(item.collectionId!, () => []).add(item);
      }
    }
    return map;
  }
}

final publicProviderProfileProvider =
    FutureProvider.family<PublicProviderProfileState, String>((
      ref,
      providerId,
    ) async {
      final profileRepo = ref.watch(profileRepositoryProvider);
      final reviewRepo = ref.watch(reviewRepositoryProvider);

      final profileResult = await profileRepo.getProviderProfileById(
        providerId,
      );
      final profile = profileResult.when(
        success: (d) => d,
        failure: (_) => null,
      );

      if (profile == null) {
        return const PublicProviderProfileState();
      }

      Profile? userProfile;
      try {
        final result = await profileRepo.getCurrentProfile(profile.profileId);
        userProfile = result.when(success: (d) => d, failure: (_) => null);
      } catch (e) {
        debugPrint('PublicProviderProfile: failed to load user profile: $e');
      }

      String? categoryName;
      try {
        final catResult = await profileRepo.getCategoryName(profile.categoryId);
        categoryName = catResult.when(success: (d) => d, failure: (_) => null);
      } catch (e) {
        debugPrint('PublicProviderProfile: failed to load category: $e');
      }

      List<PortfolioCollection> collections = [];
      List<PortfolioItem> portfolioItems = [];
      try {
        final colResult = await profileRepo.getProviderPortfolioCollections(
          providerId,
        );
        collections = colResult.when(success: (d) => d, failure: (_) => []);
        final itemResult = await profileRepo.getProviderPortfolioItems(
          providerId,
        );
        portfolioItems = itemResult.when(success: (d) => d, failure: (_) => []);
      } catch (e) {
        debugPrint('PublicProviderProfile: failed to load portfolio: $e');
      }

      List<Review> reviews = [];
      try {
        reviews = await reviewRepo.getProviderReviews(providerId);
      } catch (e) {
        debugPrint('PublicProviderProfile: failed to load reviews: $e');
      }

      return PublicProviderProfileState(
        profile: profile,
        fullName: userProfile?.fullName,
        phone: userProfile?.phone,
        city: userProfile?.city,
        district: userProfile?.district,
        avatarUrl: userProfile?.avatarUrl,
        categoryName: categoryName,
        collections: collections,
        portfolioItems: portfolioItems,
        reviews: reviews,
      );
    });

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
  if (profileCached != null &&
      !profileCached.isExpired(CachePolicy.ttlProfile)) {
    profile = profileCached.data;
  }

  final profileResult = await repository.getCurrentProfile(userId);
  final freshProfile = profileResult.when(
    success: (data) => data,
    failure: (_) => null,
  );
  if (freshProfile != null) {
    profile = freshProfile;
    await HiveCacheStore.write(
      key: profileKey,
      toJson: (p) => p.toJson(),
      data: freshProfile,
    );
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
  if (ppCached != null && !ppCached.isExpired(CachePolicy.ttlProviderProfile)) {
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

  final ppResult = results[1] as ProfileResult<ProviderProfile?>;
  final freshProviderProfile = ppResult.when(
    success: (data) => data,
    failure: (_) => null,
  );
  if (freshProviderProfile != null) {
    providerProfile = freshProviderProfile;
    await HiveCacheStore.write(
      key: providerProfileKey,
      toJson: (pp) => pp.toJson(),
      data: freshProviderProfile,
    );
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

  final portfolioItems =
      (detailResults[1] as ProfileResult<List<PortfolioItem>>).when(
        success: (data) => data,
        failure: (_) => const <PortfolioItem>[],
      );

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
