import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_loader.dart';
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/data/page_request.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/domain/profile.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../domain/category.dart';
import '../../domain/provider_search_result.dart';
import 'catalog_providers.dart';

class CustomerHomeData {
  const CustomerHomeData({
    this.categories = const [],
    this.nearbyProviders = const [],
    this.nearbyCity,
    this.nearbyDistrict,
  });

  final List<Category> categories;
  final List<ProviderSearchResult> nearbyProviders;
  final String? nearbyCity;
  final String? nearbyDistrict;
}

final customerHomeDataProvider = FutureProvider.autoDispose<CustomerHomeData>((
  ref,
) async {
  final catalogRepo = ref.watch(catalogRepositoryProvider);

  final categories = await ref.watch(activeCategoriesProvider.future);

  final auth = ref.watch(authControllerProvider);
  final uid = auth.session?.user.id;

  Profile? profile;
  if (uid != null) {
    final profileView = await ref.watch(profileViewProvider(uid).future);
    profile = profileView.profile;
  }

  final city = profile?.city ?? 'none';
  final district = profile?.district ?? 'none';
  final cacheKey = '${CachePolicy.prefixCatalog}:home:nearby:$city:$district';

  final nearbyProviders = await CacheLoader.loadListWithCache(
    ref: ref,
    cacheKey: cacheKey,
    fromJson: ProviderSearchResult.fromJson,
    ttl: CachePolicy.ttlCatalog,
    fetch: () => catalogRepo.searchProviders(
      city: profile?.city,
      district: profile?.district,
      page: const PageRequest(pageSize: 4),
    ),
    onCacheWrite: (fresh) => HiveCacheStore.writeList(
      key: cacheKey,
      toJson: (p) => p.toJson(),
      data: fresh,
    ),
  );

  return CustomerHomeData(
    categories: categories,
    nearbyProviders: nearbyProviders,
    nearbyCity: profile?.city,
    nearbyDistrict: profile?.district,
  );
});
