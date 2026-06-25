import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  });

  final List<Category> categories;
  final List<ProviderSearchResult> nearbyProviders;
}

final customerHomeDataProvider =
    FutureProvider.autoDispose<CustomerHomeData>((ref) async {
  final catalogRepo = ref.watch(catalogRepositoryProvider);

  final categories = await catalogRepo.getCategories(onlyActive: true);

  final auth = ref.watch(authControllerProvider);
  final uid = auth.session?.user.id;

  Profile? profile;
  if (uid != null) {
    final profileView = await ref.watch(profileViewProvider(uid).future);
    profile = profileView.profile;
  }

  final nearbyProviders = await catalogRepo.searchProviders(
    city: profile?.city,
    district: profile?.district,
    page: const PageRequest(pageSize: 4),
  );

  return CustomerHomeData(
    categories: categories,
    nearbyProviders: nearbyProviders,
  );
});
