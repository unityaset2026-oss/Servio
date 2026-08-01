import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/portfolio_collection.dart';
import '../domain/portfolio_item.dart';

class PortfolioRepository {
  const PortfolioRepository(this._supabase);

  static const _collectionColumns =
      'id, provider_id, title, description, sort_order, created_at';
  static const _itemColumns =
      'id, provider_id, image_url, collection_id, title, description, '
      'sort_order, created_at';

  final SupabaseClient _supabase;

  // ─── Collections ───────────────────────────────────

  Future<PortfolioCollection> createCollection(
    PortfolioCollection collection,
  ) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.createCollection',
      () async {
        final data = Map<String, dynamic>.from(collection.toJson());
        data.remove('id');
        data.remove('created_at');
        final response = await _supabase
            .from('portfolio_collections')
            .insert(data)
            .select(_collectionColumns)
            .single();
        return PortfolioCollection.fromJson(response);
      },
    );
  }

  Future<PortfolioCollection> updateCollection(
    String collectionId, {
    String? title,
    String? description,
    int? sortOrder,
  }) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.updateCollection',
      () async {
        final updates = <String, dynamic>{};
        if (title != null) updates['title'] = title;
        if (description != null) updates['description'] = description;
        if (sortOrder != null) updates['sort_order'] = sortOrder;

        final response = await _supabase
            .from('portfolio_collections')
            .update(updates)
            .eq('id', collectionId)
            .select(_collectionColumns)
            .single();
        return PortfolioCollection.fromJson(response);
      },
    );
  }

  Future<void> deleteCollection(String collectionId) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.deleteCollection',
      () async {
        await _supabase
            .from('portfolio_collections')
            .delete()
            .eq('id', collectionId);
      },
    );
  }

  Future<List<PortfolioCollection>> getCollections(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.getCollections',
      () async {
        final response = await _supabase
            .from('portfolio_collections')
            .select(_collectionColumns)
            .eq('provider_id', providerId)
            .order('sort_order', ascending: true)
            .range(page.from, page.to);
        return response.map(PortfolioCollection.fromJson).toList();
      },
    );
  }

  Future<List<PortfolioCollection>> updateCollectionsSortOrder(
    List<PortfolioCollection> ordered,
  ) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.updateCollectionsSortOrder',
      () async {
        for (var i = 0; i < ordered.length; i++) {
          await _supabase
              .from('portfolio_collections')
              .update({'sort_order': i})
              .eq('id', ordered[i].id);
        }
        return ordered.asMap().entries.map((e) {
          return e.value.copyWith(sortOrder: e.key);
        }).toList();
      },
    );
  }

  // ─── Items (images) ────────────────────────────────

  Future<PortfolioItem> addItemToCollection({
    required String providerId,
    required String collectionId,
    required String imageUrl,
    int? sortOrder,
  }) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.addItemToCollection',
      () async {
        final response = await _supabase
            .from('portfolio_items')
            .insert({
              'provider_id': providerId,
              'collection_id': collectionId,
              'image_url': imageUrl,
              ...?(sortOrder == null ? null : {'sort_order': sortOrder}),
            })
            .select(_itemColumns)
            .single();
        return PortfolioItem.fromJson(response);
      },
    );
  }

  Future<List<PortfolioItem>> getCollectionItems(String collectionId) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.getCollectionItems',
      () async {
        final response = await _supabase
            .from('portfolio_items')
            .select(_itemColumns)
            .eq('collection_id', collectionId)
            .order('sort_order', ascending: true);
        return response.map(PortfolioItem.fromJson).toList();
      },
    );
  }

  Future<List<PortfolioItem>> getAllItems(String providerId) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.getAllItems',
      () async {
        final response = await _supabase
            .from('portfolio_items')
            .select(_itemColumns)
            .eq('provider_id', providerId)
            .order('sort_order', ascending: true);
        return response.map(PortfolioItem.fromJson).toList();
      },
    );
  }

  Future<void> deleteItem(String itemId) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.deleteItem',
      () async {
        await _supabase.from('portfolio_items').delete().eq('id', itemId);
      },
    );
  }

  Future<List<PortfolioItem>> updateItemsSortOrder(
    List<PortfolioItem> ordered,
  ) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.updateItemsSortOrder',
      () async {
        for (var i = 0; i < ordered.length; i++) {
          await _supabase
              .from('portfolio_items')
              .update({'sort_order': i})
              .eq('id', ordered[i].id);
        }
        final collectionId = ordered.first.collectionId;
        if (collectionId == null) return ordered;
        final response = await _supabase
            .from('portfolio_items')
            .select(_itemColumns)
            .eq('collection_id', collectionId)
            .order('sort_order', ascending: true);
        return response.map(PortfolioItem.fromJson).toList();
      },
    );
  }
}
