import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/page_request.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/catalog_repository.dart';
import '../../domain/category.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.watch(supabaseClientProvider));
});

final activeCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  if (!SupabaseConfig.hasCredentials) return const <Category>[];
  return ref.watch(catalogRepositoryProvider).getCategories();
});

final catalogControllerProvider =
    StateNotifierProvider<
      CatalogController,
      AsyncControllerState<List<Category>>
    >((ref) {
      return CatalogController(ref.watch(catalogRepositoryProvider));
    });

class CatalogController
    extends StateNotifier<AsyncControllerState<List<Category>>> {
  CatalogController(this._repository) : super(const AsyncControllerState());

  final CatalogRepository _repository;

  Future<void> loadCategories({
    bool onlyActive = true,
    PageRequest page = const PageRequest(pageSize: PageRequest.maxPageSize),
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      if (!SupabaseConfig.hasCredentials) {
        state = state.copyWith(isLoading: false, data: const <Category>[]);
        return;
      }

      final categories = await _repository.getCategories(
        onlyActive: onlyActive,
        page: page,
      );
      state = state.copyWith(isLoading: false, data: categories);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
    }
  }
}
