import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/category.dart';

class CatalogRepository {
  const CatalogRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<List<Category>> getCategories({bool onlyActive = true}) async {
    return SupabaseErrorMapper.guard(
      'CatalogRepository.getCategories',
      () async {
        final query = _supabase.from('categories').select();
        final filteredQuery = onlyActive ? query.eq('is_active', true) : query;
        final response = await filteredQuery.order(
          'sort_order',
          ascending: true,
        );
        return response.map(Category.fromJson).toList();
      },
    );
  }

  Future<Category?> getCategory(String categoryId) async {
    return SupabaseErrorMapper.guard('CatalogRepository.getCategory', () async {
      final response = await _supabase
          .from('categories')
          .select()
          .eq('id', categoryId)
          .maybeSingle();
      return response == null ? null : Category.fromJson(response);
    });
  }
}
