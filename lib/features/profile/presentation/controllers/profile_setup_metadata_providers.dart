import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_loader.dart';
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../data/profile_setup_metadata_repository.dart';
import '../../domain/profile_setup_metadata.dart';

final profileSetupMetadataRepositoryProvider =
    Provider<ProfileSetupMetadataRepository>((ref) {
      return ProfileSetupMetadataRepository(ref.watch(supabaseClientProvider));
    });

final activeServiceCitiesProvider = FutureProvider<List<ServiceCity>>((
  ref,
) async {
  if (!SupabaseConfig.hasCredentials) return const <ServiceCity>[];

  return CacheLoader.loadListWithCache<ServiceCity>(
    ref: ref,
    cacheKey: CachePolicy.prefixCities,
    fromJson: ServiceCity.fromJson,
    ttl: CachePolicy.ttlCities,
    fetch: () =>
        ref.watch(profileSetupMetadataRepositoryProvider).getCities(),
    onCacheWrite: (data) => HiveCacheStore.writeList(
      key: CachePolicy.prefixCities,
      toJson: (c) => c.toJson(),
      data: data,
    ),
  );
});

final activeServiceRegionsProvider = FutureProvider<List<ServiceRegion>>((
  ref,
) async {
  if (!SupabaseConfig.hasCredentials) return const <ServiceRegion>[];

  return CacheLoader.loadListWithCache<ServiceRegion>(
    ref: ref,
    cacheKey: CachePolicy.prefixRegions,
    fromJson: ServiceRegion.fromJson,
    ttl: CachePolicy.ttlRegions,
    fetch: () =>
        ref.watch(profileSetupMetadataRepositoryProvider).getServiceRegions(),
    onCacheWrite: (data) => HiveCacheStore.writeList(
      key: CachePolicy.prefixRegions,
      toJson: (r) => r.toJson(),
      data: data,
    ),
  );
});

final activeProviderDocumentTypesProvider =
    FutureProvider<List<ProviderDocumentType>>((ref) async {
      if (!SupabaseConfig.hasCredentials) return const <ProviderDocumentType>[];

      return CacheLoader.loadListWithCache<ProviderDocumentType>(
        ref: ref,
        cacheKey: CachePolicy.prefixDocTypes,
        fromJson: ProviderDocumentType.fromJson,
        ttl: CachePolicy.ttlDocTypes,
        fetch: () => ref
            .watch(profileSetupMetadataRepositoryProvider)
            .getProviderDocumentTypes(),
        onCacheWrite: (data) => HiveCacheStore.writeList(
          key: CachePolicy.prefixDocTypes,
          toJson: (d) => d.toJson(),
          data: data,
        ),
      );
    });
