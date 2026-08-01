import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/errors/repository_exception.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../../../core/utils/non_blocking_error_logger.dart';
import '../../../media/data/media_repository.dart';
import '../../../media/domain/media_entity_type.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../data/portfolio_repository.dart';
import '../../domain/portfolio_collection.dart';
import '../../domain/portfolio_item.dart';
import 'portfolio_providers.dart';

class PortfolioState {
  final List<PortfolioCollection> collections;
  final Map<String, List<PortfolioItem>> itemsByCollection;
  final bool isLoading;
  final bool isUploading;
  final RepositoryException? failure;

  const PortfolioState({
    this.collections = const [],
    this.itemsByCollection = const {},
    this.isLoading = false,
    this.isUploading = false,
    this.failure,
  });

  PortfolioState copyWith({
    List<PortfolioCollection>? collections,
    Map<String, List<PortfolioItem>>? itemsByCollection,
    bool? isLoading,
    bool? isUploading,
    RepositoryException? failure,
    bool clearFailure = false,
  }) {
    return PortfolioState(
      collections: collections ?? this.collections,
      itemsByCollection: itemsByCollection ?? this.itemsByCollection,
      isLoading: isLoading ?? this.isLoading,
      isUploading: isUploading ?? this.isUploading,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}

class PortfolioController extends StateNotifier<PortfolioState> {
  PortfolioController({
    required PortfolioRepository portfolioRepository,
    required MediaRepository mediaRepository,
    void Function(String providerId)? onPortfolioChanged,
  }) : _portfolioRepository = portfolioRepository,
       _mediaRepository = mediaRepository,
       _onPortfolioChanged = onPortfolioChanged,
       super(const PortfolioState());

  final PortfolioRepository _portfolioRepository;
  final MediaRepository _mediaRepository;
  final void Function(String providerId)? _onPortfolioChanged;

  String? _currentProviderId;

  Future<void> _invalidatePortfolioCache({String? providerId}) async {
    final effectiveProviderId = providerId ?? _currentProviderId;
    if (effectiveProviderId != null) {
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixPortfolio);
    }
    await HiveCacheStore.clearByPrefix(CachePolicy.prefixProviderProfile);
    if (effectiveProviderId != null) {
      _onPortfolioChanged?.call(effectiveProviderId);
    }
  }

  Future<void> loadPortfolio(String providerId) async {
    _currentProviderId = providerId;
    final cacheKey = '${CachePolicy.prefixPortfolio}:$providerId';
    var hasCachedData = false;

    if (state.collections.isEmpty && state.itemsByCollection.isEmpty) {
      final cachedCol = await HiveCacheStore.readList<PortfolioCollection>(
        key: '$cacheKey:collections',
        fromJson: PortfolioCollection.fromJson,
        ttl: CachePolicy.ttlPortfolio,
      );
      final cachedItems = await HiveCacheStore.readList<PortfolioItem>(
        key: '$cacheKey:items',
        fromJson: PortfolioItem.fromJson,
        ttl: CachePolicy.ttlPortfolio,
      );

      if (cachedCol != null &&
          !cachedCol.isExpired(CachePolicy.ttlPortfolio) &&
          cachedItems != null &&
          !cachedItems.isExpired(CachePolicy.ttlPortfolio)) {
        final itemsByCol = <String, List<PortfolioItem>>{};
        for (final item in cachedItems.data) {
          final colId = item.collectionId;
          if (colId != null) {
            itemsByCol.putIfAbsent(colId, () => []).add(item);
          }
        }
        state = state.copyWith(
          collections: cachedCol.data,
          itemsByCollection: itemsByCol,
        );
        hasCachedData = true;
      }
    }

    if (!hasCachedData) {
      state = state.copyWith(isLoading: true, clearFailure: true);
    } else {
      state = state.copyWith(clearFailure: true);
    }
    try {
      final collections = await _portfolioRepository.getCollections(providerId);
      final allItems = await _portfolioRepository.getAllItems(providerId);

      final itemsByCol = <String, List<PortfolioItem>>{};
      for (final item in allItems) {
        final colId = item.collectionId;
        if (colId != null) {
          itemsByCol.putIfAbsent(colId, () => []).add(item);
        }
      }

      state = state.copyWith(
        collections: collections,
        itemsByCollection: itemsByCol,
        isLoading: false,
      );

      await HiveCacheStore.writeList(
        key: '$cacheKey:collections',
        toJson: (c) => c.toJson(),
        data: collections,
      );
      await HiveCacheStore.writeList(
        key: '$cacheKey:items',
        toJson: (i) => i.toJson(),
        data: allItems,
      );
    } catch (e) {
      if (hasCachedData) {
        state = state.copyWith(isLoading: false);
        return;
      }
      state = state.copyWith(
        isLoading: false,
        failure: repositoryExceptionFromObject(e),
      );
    }
  }

  Future<void> createCollection({
    required String providerId,
    required String title,
    String? description,
  }) async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    try {
      final collection = await _portfolioRepository.createCollection(
        PortfolioCollection(
          id: '',
          providerId: providerId,
          title: title,
          description: description,
          sortOrder: state.collections.length,
        ),
      );

      state = state.copyWith(
        collections: [...state.collections, collection],
        isLoading: false,
      );
      await _invalidatePortfolioCache(providerId: providerId);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        failure: repositoryExceptionFromObject(e),
      );
    }
  }

  Future<void> addImageToCollection({
    required String providerId,
    required String collectionId,
    required File file,
  }) async {
    state = state.copyWith(isUploading: true, clearFailure: true);
    String? uploadedObjectKey;
    try {
      final fileName = p.basename(file.path);
      final contentType = lookupMimeType(file.path) ?? 'image/jpeg';

      final mediaFile = await _mediaRepository.uploadMedia(
        entityType: MediaEntityType.portfolio,
        entityId: providerId,
        file: file,
        fileName: fileName,
        contentType: contentType,
      );
      uploadedObjectKey = mediaFile.objectKey;

      final existing = state.itemsByCollection[collectionId] ?? [];
      final item = await _portfolioRepository.addItemToCollection(
        providerId: providerId,
        collectionId: collectionId,
        imageUrl: mediaFile.url,
        sortOrder: existing.length,
      );

      final updatedItems = {...state.itemsByCollection};
      updatedItems[collectionId] = [...existing, item];

      state = state.copyWith(
        itemsByCollection: updatedItems,
        isUploading: false,
      );
      await _invalidatePortfolioCache(providerId: providerId);
    } catch (e) {
      if (uploadedObjectKey != null) {
        try {
          await _mediaRepository.deleteMedia(uploadedObjectKey);
          await _mediaRepository.deleteMediaFileRecord(uploadedObjectKey);
        } catch (error) {
          logNonBlockingError(
            'Portfolio: uploaded media rollback cleanup failed',
            error,
          );
        }
      }
      state = state.copyWith(
        isUploading: false,
        failure: repositoryExceptionFromObject(e),
      );
    }
  }

  Future<void> updateCollection({
    required String collectionId,
    required String title,
    String? description,
  }) async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    try {
      final updated = await _portfolioRepository.updateCollection(
        collectionId,
        title: title,
        description: description,
      );

      state = state.copyWith(
        collections: state.collections
            .map((c) => c.id == collectionId ? updated : c)
            .toList(),
        isLoading: false,
      );
      await _invalidatePortfolioCache();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        failure: repositoryExceptionFromObject(e),
      );
    }
  }

  Future<void> deleteCollection(String collectionId) async {
    final items = state.itemsByCollection[collectionId] ?? [];

    state = state.copyWith(isLoading: true, clearFailure: true);
    try {
      // Cleanup R2 for all items in the collection
      for (final item in items) {
        try {
          final mediaFiles = await _mediaRepository.getMediaForEntity(
            MediaEntityType.portfolio,
            item.providerId,
          );
          final matchingMediaFiles = mediaFiles.where(
            (m) => m.url == item.imageUrl,
          );
          if (matchingMediaFiles.isEmpty) continue;
          final mediaFile = matchingMediaFiles.first;
          await _mediaRepository.deleteMedia(mediaFile.objectKey);
          await _mediaRepository.deleteMediaFileRecord(mediaFile.objectKey);
        } catch (error) {
          logNonBlockingError(
            'Portfolio: collection item media cleanup failed',
            error,
          );
        }
      }

      await _portfolioRepository.deleteCollection(collectionId);

      final updatedItems = Map<String, List<PortfolioItem>>.from(
        state.itemsByCollection,
      );
      updatedItems.remove(collectionId);

      state = state.copyWith(
        collections: state.collections
            .where((c) => c.id != collectionId)
            .toList(),
        itemsByCollection: updatedItems,
        isLoading: false,
      );
      await _invalidatePortfolioCache();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        failure: repositoryExceptionFromObject(e),
      );
    }
  }

  Future<void> deleteImage(String itemId) async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    try {
      // Find the item and its collection
      String? collectionId;
      PortfolioItem? target;
      for (final entry in state.itemsByCollection.entries) {
        for (final item in entry.value) {
          if (item.id == itemId) {
            collectionId = entry.key;
            target = item;
            break;
          }
        }
        if (target != null) break;
      }
      if (target == null) return;

      final t = target;
      try {
        final mediaFiles = await _mediaRepository.getMediaForEntity(
          MediaEntityType.portfolio,
          t.providerId,
        );
        final matchingMediaFiles = mediaFiles.where((m) => m.url == t.imageUrl);
        if (matchingMediaFiles.isNotEmpty) {
          final mediaFile = matchingMediaFiles.first;
          await _mediaRepository.deleteMedia(mediaFile.objectKey);
          await _mediaRepository.deleteMediaFileRecord(mediaFile.objectKey);
        }
      } catch (error) {
        logNonBlockingError('Portfolio: image media cleanup failed', error);
      }

      await _portfolioRepository.deleteItem(itemId);

      if (collectionId != null) {
        final updatedItems = {...state.itemsByCollection};
        updatedItems[collectionId] = updatedItems[collectionId]!
            .where((i) => i.id != itemId)
            .toList();
        state = state.copyWith(
          itemsByCollection: updatedItems,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
      await _invalidatePortfolioCache();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        failure: repositoryExceptionFromObject(e),
      );
    }
  }

  Future<void> reorderCollectionImages({
    required String collectionId,
    required int oldIndex,
    required int newIndex,
  }) async {
    final items = List<PortfolioItem>.from(
      state.itemsByCollection[collectionId] ?? [],
    );
    if (items.length < 2) return;

    final movedIndex = oldIndex < newIndex ? newIndex - 1 : newIndex;
    final item = items.removeAt(oldIndex);
    items.insert(movedIndex, item);

    final updatedItems = {...state.itemsByCollection};
    updatedItems[collectionId] = items;
    state = state.copyWith(itemsByCollection: updatedItems);

    try {
      final result = await _portfolioRepository.updateItemsSortOrder(items);
      updatedItems[collectionId] = result;
      state = state.copyWith(itemsByCollection: updatedItems);
      await _invalidatePortfolioCache();
    } catch (e) {
      state = state.copyWith(failure: repositoryExceptionFromObject(e));
    }
  }

  Future<void> reorderCollections(int oldIndex, int newIndex) async {
    final collections = List<PortfolioCollection>.from(state.collections);
    final movedIndex = oldIndex < newIndex ? newIndex - 1 : newIndex;
    final item = collections.removeAt(oldIndex);
    collections.insert(movedIndex, item);

    state = state.copyWith(collections: collections);

    try {
      final result = await _portfolioRepository.updateCollectionsSortOrder(
        collections,
      );
      state = state.copyWith(collections: result);
      await _invalidatePortfolioCache();
    } catch (e) {
      state = state.copyWith(failure: repositoryExceptionFromObject(e));
    }
  }
}

final portfolioControllerProvider =
    StateNotifierProvider<PortfolioController, PortfolioState>((ref) {
      return PortfolioController(
        portfolioRepository: ref.watch(portfolioRepositoryProvider),
        mediaRepository: ref.watch(mediaRepositoryProvider),
        onPortfolioChanged: (providerId) {
          ref.invalidate(publicProviderProfileProvider(providerId));
          ref.invalidate(providerProfileByIdProvider(providerId));
          ref.invalidate(profileViewProvider);
        },
      );
    });
