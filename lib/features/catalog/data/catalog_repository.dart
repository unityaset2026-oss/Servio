import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/category.dart';
import '../domain/provider_search_result.dart';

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

  /// Searches provider profiles with optional filters.
  ///
  /// Returns a flat list of [ProviderSearchResult] combining data from
  /// provider_profiles, profiles, and categories.
  Future<List<ProviderSearchResult>> searchProviders({
    String? query,
    String? categoryId,
    String? city,
    String? district,
    double? minRating,
    String sortBy = 'rating',
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'CatalogRepository.searchProviders',
      () async {
        const selectClause =
            'id, profile_id, title, description, avg_rating, total_reviews, '
            'total_jobs, is_available, '
            'profile:profiles!provider_profiles_profile_id_fkey!inner('
            'full_name, phone, avatar_url, city, district), '
            'categories!inner(name)';

        // Build filter chain (stays as PostgrestFilterBuilder)
        var filtered = _supabase.from('provider_profiles').select(selectClause);

        if (query != null && query.trim().isNotEmpty) {
          final q = query.trim();
          filtered = filtered.or('title.ilike.%$q%,description.ilike.%$q%');
        }

        if (categoryId != null) {
          filtered = filtered.eq('category_id', categoryId);
        }

        if (city != null && city.trim().isNotEmpty) {
          filtered = filtered.eq('profile.city', city.trim());
        }

        if (district != null && district.trim().isNotEmpty) {
          filtered = filtered.eq('profile.district', district.trim());
        }

        if (minRating != null) {
          filtered = filtered.gte('avg_rating', minRating);
        }

        filtered = filtered.eq('verification_status', 'approved');

        // Apply ordering and pagination
        final sortColumn = _sortColumn(sortBy);
        final ascending =
            sortBy == 'rating' || sortBy == 'reviews' || sortBy == 'jobs';
        final data = await filtered
            .order(sortColumn, ascending: !ascending)
            .range(page.from, page.to);
        final portfolioCovers = await _tryGetPortfolioCoverUrls(
          data.map((row) => row['id'] as String),
        );
        final activePromotions = await _tryGetActivePromotions(
          data.map((row) => row['id'] as String),
        );

        final results = data
            .map(
              (row) => _mapSearchResult(
                row,
                portfolioImageUrl: portfolioCovers[row['id'] as String],
                activePromotion: activePromotions[row['id'] as String],
              ),
            )
            .toList();

        // Promotion is a limited boost: availability stays ahead of paid order.
        results.sort((a, b) {
          final availability = _compareBoolDesc(a.isAvailable, b.isAvailable);
          if (availability != 0) return availability;
          if (a.isBoosted && !b.isBoosted) return -1;
          if (!a.isBoosted && b.isBoosted) return 1;
          return 0;
        });

        return results;
      },
    );
  }

  String _sortColumn(String sortBy) {
    switch (sortBy) {
      case 'reviews':
        return 'total_reviews';
      case 'jobs':
        return 'total_jobs';
      default:
        return 'avg_rating';
    }
  }

  int _compareBoolDesc(bool? a, bool? b) {
    if (a == b) return 0;
    if (a == true) return -1;
    if (b == true) return 1;
    return 0;
  }

  Future<Map<String, Map<String, dynamic>>> _getActivePromotions(
    Iterable<String> providerIds,
  ) async {
    final ids = providerIds.toSet().toList();
    if (ids.isEmpty) return const {};
    final now = DateTime.now().toUtc().toIso8601String();

    final rows = await _supabase
        .from('provider_promotions')
        .select('provider_id, end_time')
        .inFilter('provider_id', ids)
        .eq('status', 'active')
        .lte('start_time', now)
        .gt('end_time', now);

    final result = <String, Map<String, dynamic>>{};
    for (final row in rows) {
      final providerId = row['provider_id'] as String?;
      if (providerId == null) continue;
      result.putIfAbsent(providerId, () => row);
    }
    return result;
  }

  Future<Map<String, Map<String, dynamic>>> _tryGetActivePromotions(
    Iterable<String> providerIds,
  ) async {
    try {
      return await _getActivePromotions(providerIds);
    } catch (_) {
      return const {};
    }
  }

  Future<Map<String, String>> _getPortfolioCoverUrls(
    Iterable<String> providerIds,
  ) async {
    final ids = providerIds.toSet().toList();
    if (ids.isEmpty) return const {};

    final rows = await _supabase
        .from('portfolio_items')
        .select('provider_id, image_url')
        .inFilter('provider_id', ids)
        .order('sort_order', ascending: true)
        .order('created_at', ascending: true);

    final covers = <String, String>{};
    for (final row in rows) {
      final providerId = row['provider_id'] as String?;
      final imageUrl = row['image_url'] as String?;
      if (providerId == null || imageUrl == null || imageUrl.isEmpty) {
        continue;
      }
      covers.putIfAbsent(providerId, () => imageUrl);
    }
    return covers;
  }

  Future<Map<String, String>> _tryGetPortfolioCoverUrls(
    Iterable<String> providerIds,
  ) async {
    try {
      return await _getPortfolioCoverUrls(providerIds);
    } catch (_) {
      return const {};
    }
  }

  ProviderSearchResult _mapSearchResult(
    Map<String, dynamic> row, {
    String? portfolioImageUrl,
    Map<String, dynamic>? activePromotion,
  }) {
    final profiles = row['profile'] as Map<String, dynamic>?;
    final categories = row['categories'] as Map<String, dynamic>?;
    final isBoosted = activePromotion != null;
    final boostEnd = activePromotion != null
        ? DateTime.tryParse(activePromotion['end_time'] as String? ?? '')
        : null;
    return ProviderSearchResult(
      id: row['id'] as String,
      profileId: row['profile_id'] as String?,
      title: row['title'] as String?,
      description: row['description'] as String?,
      avgRating: (row['avg_rating'] as num?)?.toDouble(),
      totalReviews: row['total_reviews'] as int?,
      totalJobs: row['total_jobs'] as int?,
      isAvailable: row['is_available'] as bool?,
      fullName: profiles?['full_name'] as String?,
      phone: profiles?['phone'] as String?,
      avatarUrl: profiles?['avatar_url'] as String?,
      portfolioImageUrl: portfolioImageUrl,
      city: profiles?['city'] as String?,
      district: profiles?['district'] as String?,
      categoryName: categories?['name'] as String?,
      isBoosted: isBoosted,
      boostEnd: boostEnd,
    );
  }
}
