import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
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
        final normalizedQuery = _blankToNull(query);
        final normalizedCity = _blankToNull(city);
        final normalizedDistrict = _blankToNull(district);
        try {
          return await _searchProvidersRanked(
            query: normalizedQuery,
            categoryId: categoryId,
            city: normalizedCity,
            district: normalizedDistrict,
            minRating: minRating,
            sortBy: sortBy,
            page: page,
          );
        } on PostgrestException catch (error) {
          if (error.code != 'PGRST202') rethrow;
          debugPrint(
            'CatalogRepository: RPC search failed (${error.code}), '
            'falling back to direct query',
          );
          return _searchProvidersFallback(
            query: normalizedQuery,
            categoryId: categoryId,
            city: normalizedCity,
            district: normalizedDistrict,
            minRating: minRating,
            sortBy: sortBy,
            page: page,
          );
        }
      },
    );
  }

  Future<List<ProviderSearchResult>> _searchProvidersRanked({
    String? query,
    String? categoryId,
    String? city,
    String? district,
    double? minRating,
    String sortBy = 'rating',
    PageRequest page = const PageRequest(),
  }) async {
    final response = await _supabase.rpc(
      'search_providers_ranked',
      params: {
        'p_query': query,
        'p_category_id': categoryId,
        'p_city': city,
        'p_district': district,
        'p_min_rating': minRating,
        'p_sort_by': sortBy,
        'p_limit': page.effectivePageSize,
        'p_offset': page.from,
      },
    );

    final rows = _decodeRows(response);
    final portfolioCovers = await _tryGetPortfolioCoverUrls(
      rows.map((row) => row['id'] as String),
    );

    return rows
        .map(
          (row) => _mapSearchResult(
            row,
            portfolioImageUrl: portfolioCovers[row['id'] as String],
          ),
        )
        .toList();
  }

  Future<List<ProviderSearchResult>> _searchProvidersFallback({
    String? query,
    String? categoryId,
    String? city,
    String? district,
    double? minRating,
    String sortBy = 'rating',
    PageRequest page = const PageRequest(),
  }) async {
    const selectClause =
        'id, profile_id, title, description, avg_rating, total_reviews, '
        'total_jobs, is_available, '
        'profile:profiles!inner('
        'full_name, phone, avatar_url, city, district, latitude, longitude), '
        'categories!inner(name)';

    var filtered = _supabase.from('provider_profiles').select(selectClause);

    if (categoryId != null) {
      filtered = filtered.eq('category_id', categoryId);
    }

    if (city != null) {
      filtered = filtered.eq('profile.city', city);
    }

    if (district != null) {
      filtered = filtered.eq('profile.district', district);
    }

    if (minRating != null) {
      filtered = filtered.gte('avg_rating', minRating);
    }

    filtered = filtered.eq('verification_status', 'approved');

    final sortColumn = _sortColumn(sortBy);
    final ascending =
        sortBy == 'rating' || sortBy == 'reviews' || sortBy == 'jobs';
    final fallbackPage = query == null
        ? page
        : PageRequest(page: page.page, pageSize: PageRequest.maxPageSize);
    final data = await filtered
        .order(sortColumn, ascending: !ascending)
        .range(fallbackPage.from, fallbackPage.to);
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
    if (query != null) {
      results.removeWhere((result) => !_matchesQuery(result, query));
    }

    results.sort((a, b) {
      final availability = _compareBoolDesc(a.isAvailable, b.isAvailable);
      if (availability != 0) return availability;
      if (a.isBoosted && !b.isBoosted) return -1;
      if (!a.isBoosted && b.isBoosted) return 1;
      return 0;
    });

    return results;
  }

  String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  bool _matchesQuery(ProviderSearchResult result, String query) {
    final normalizedQuery = query.toLowerCase();
    final searchable = [
      result.fullName,
      result.title,
      result.description,
      result.categoryName,
      result.city,
      result.district,
    ].whereType<String>().join(' ').toLowerCase();
    return searchable.contains(normalizedQuery);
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
        .eq('promotion_type', 'profile_boost')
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
    final isBoosted = activePromotion != null || row['is_boosted'] == true;
    final boostEndValue = activePromotion?['end_time'] ?? row['boost_end'];
    final boostEnd = boostEndValue is String
        ? DateTime.tryParse(boostEndValue)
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
      latitude: (profiles?['latitude'] as num?)?.toDouble(),
      longitude: (profiles?['longitude'] as num?)?.toDouble(),
      categoryName: categories?['name'] as String?,
      isBoosted: isBoosted,
      boostEnd: boostEnd,
    );
  }

  List<Map<String, dynamic>> _decodeRows(dynamic response) {
    if (response == null) return const [];
    final data = response is String ? jsonDecode(response) : response;
    if (data is! List) return const [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
}
