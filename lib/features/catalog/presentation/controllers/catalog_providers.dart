import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../data/catalog_repository.dart';
import '../../domain/category.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.watch(supabaseClientProvider));
});

final activeCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  if (!SupabaseConfig.hasCredentials) return const <Category>[];
  return ref.watch(catalogRepositoryProvider).getCategories();
});
