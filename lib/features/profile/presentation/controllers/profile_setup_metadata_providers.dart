import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/metadata_cache_store.dart';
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

  final cacheEntry = await MetadataCacheStore.read(MetadataCacheStore.keyCities);
  if (cacheEntry != null && !cacheEntry.isExpired(MetadataCacheStore.ttlCities)) {
    try {
      final cached = (jsonDecode(cacheEntry.payload) as List)
          .map((e) => ServiceCity.fromJson(e as Map<String, dynamic>))
          .toList();
      _refreshCitiesInBackground(ref);
      return cached;
    } catch (_) {
      // Fall through to network
    }
  }

  return _fetchAndCacheCities(ref);
});

Future<List<ServiceCity>> _fetchAndCacheCities(Ref ref) async {
  final cities = await ref
      .watch(profileSetupMetadataRepositoryProvider)
      .getCities();
  final payload = jsonEncode(cities.map((c) => c.toJson()).toList());
  await MetadataCacheStore.write(
    MetadataCacheStore.keyCities,
    payload,
    1,
  );
  return cities;
}

void _refreshCitiesInBackground(Ref ref) {
  Future.microtask(() async {
    try {
      final cities = await ref
          .read(profileSetupMetadataRepositoryProvider)
          .getCities();
      final payload = jsonEncode(cities.map((c) => c.toJson()).toList());
      await MetadataCacheStore.write(
        MetadataCacheStore.keyCities,
        payload,
        1,
      );
      ref.invalidate(activeServiceCitiesProvider);
    } catch (_) {}
  });
}

final activeServiceRegionsProvider = FutureProvider<List<ServiceRegion>>((
  ref,
) async {
  if (!SupabaseConfig.hasCredentials) return const <ServiceRegion>[];

  final cacheEntry = await MetadataCacheStore.read(MetadataCacheStore.keyRegions);
  if (cacheEntry != null && !cacheEntry.isExpired(MetadataCacheStore.ttlRegions)) {
    try {
      final cached = (jsonDecode(cacheEntry.payload) as List)
          .map((e) => ServiceRegion.fromJson(e as Map<String, dynamic>))
          .toList();
      _refreshRegionsInBackground(ref);
      return cached;
    } catch (_) {
      // Fall through to network
    }
  }

  return _fetchAndCacheRegions(ref);
});

Future<List<ServiceRegion>> _fetchAndCacheRegions(Ref ref) async {
  final regions = await ref
      .watch(profileSetupMetadataRepositoryProvider)
      .getServiceRegions();
  final payload = jsonEncode(regions.map((r) => r.toJson()).toList());
  await MetadataCacheStore.write(
    MetadataCacheStore.keyRegions,
    payload,
    1,
  );
  return regions;
}

void _refreshRegionsInBackground(Ref ref) {
  Future.microtask(() async {
    try {
      final regions = await ref
          .read(profileSetupMetadataRepositoryProvider)
          .getServiceRegions();
      final payload = jsonEncode(regions.map((r) => r.toJson()).toList());
      await MetadataCacheStore.write(
        MetadataCacheStore.keyRegions,
        payload,
        1,
      );
      ref.invalidate(activeServiceRegionsProvider);
    } catch (_) {}
  });
}

final activeProviderDocumentTypesProvider =
    FutureProvider<List<ProviderDocumentType>>((ref) async {
      if (!SupabaseConfig.hasCredentials) return const <ProviderDocumentType>[];

      final cacheEntry = await MetadataCacheStore.read(
        MetadataCacheStore.keyDocTypes,
      );
      if (cacheEntry != null &&
          !cacheEntry.isExpired(MetadataCacheStore.ttlDocTypes)) {
        try {
          final cached = (jsonDecode(cacheEntry.payload) as List)
              .map((e) =>
                  ProviderDocumentType.fromJson(e as Map<String, dynamic>))
              .toList();
          _refreshDocTypesInBackground(ref);
          return cached;
        } catch (_) {
          // Fall through to network
        }
      }

      return _fetchAndCacheDocTypes(ref);
    });

Future<List<ProviderDocumentType>> _fetchAndCacheDocTypes(Ref ref) async {
  final docTypes = await ref
      .watch(profileSetupMetadataRepositoryProvider)
      .getProviderDocumentTypes();
  final payload = jsonEncode(docTypes.map((d) => d.toJson()).toList());
  await MetadataCacheStore.write(
    MetadataCacheStore.keyDocTypes,
    payload,
    1,
  );
  return docTypes;
}

void _refreshDocTypesInBackground(Ref ref) {
  Future.microtask(() async {
    try {
      final docTypes = await ref
          .read(profileSetupMetadataRepositoryProvider)
          .getProviderDocumentTypes();
      final payload = jsonEncode(docTypes.map((d) => d.toJson()).toList());
      await MetadataCacheStore.write(
        MetadataCacheStore.keyDocTypes,
        payload,
        1,
      );
      ref.invalidate(activeProviderDocumentTypesProvider);
    } catch (_) {}
  });
}
