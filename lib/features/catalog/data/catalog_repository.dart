import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/category.dart';

class CatalogRepository {
  const CatalogRepository(this._supabase);

  static const _categoryColumns =
      'id, name, slug, icon, parent_id, sort_order, is_active, created_at';

  final SupabaseClient _supabase;

  Future<List<Category>> getCategories({
    bool onlyActive = true,
    PageRequest page = const PageRequest(pageSize: PageRequest.maxPageSize),
  }) async {
    return SupabaseErrorMapper.guard(
      'CatalogRepository.getCategories',
      () async {
        final query = _supabase.from('categories').select(_categoryColumns);
        final filteredQuery = onlyActive ? query.eq('is_active', true) : query;
        final response = await filteredQuery
            .order('sort_order', ascending: true)
            .range(page.from, page.to);
        return response.map(Category.fromJson).toList();
      },
    );
  }

  Future<Category?> getCategory(String categoryId) async {
    return SupabaseErrorMapper.guard('CatalogRepository.getCategory', () async {
      final response = await _supabase
          .from('categories')
          .select(_categoryColumns)
          .eq('id', categoryId)
          .maybeSingle();
      return response == null ? null : Category.fromJson(response);
    });
  }
}
