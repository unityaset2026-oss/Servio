import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/media/data/media_repository.dart';
import 'package:servio/features/media/domain/media_entity_type.dart';
import 'package:servio/features/media/domain/media_file.dart';
import 'package:servio/features/provider_portfolio/data/portfolio_repository.dart';
import 'package:servio/features/provider_portfolio/domain/portfolio_collection.dart';
import 'package:servio/features/provider_portfolio/domain/portfolio_item.dart';
import 'package:servio/features/provider_portfolio/presentation/controllers/portfolio_controller.dart';

class MockPortfolioRepository extends Mock implements PortfolioRepository {}

class MockMediaRepository extends Mock implements MediaRepository {}

void main() {
  late PortfolioController controller;
  late MockPortfolioRepository mockPortfolioRepo;
  late MockMediaRepository mockMediaRepo;

  setUpAll(() {
    registerFallbackValue(MediaEntityType.portfolio);
    registerFallbackValue(File(''));
    registerFallbackValue(
      const PortfolioCollection(id: '', providerId: '', title: ''),
    );
    registerFallbackValue(
      const PortfolioItem(id: '', providerId: '', imageUrl: '', sortOrder: 0),
    );
  });

  setUp(() {
    mockPortfolioRepo = MockPortfolioRepository();
    mockMediaRepo = MockMediaRepository();
    controller = PortfolioController(
      portfolioRepository: mockPortfolioRepo,
      mediaRepository: mockMediaRepo,
    );
  });

  group('loadPortfolio', () {
    const providerId = 'p1';

    test('loads collections and items', () async {
      final collections = [
        const PortfolioCollection(
          id: 'c1',
          providerId: providerId,
          title: 'Test',
        ),
      ];
      final items = [
        const PortfolioItem(
          id: 'i1',
          providerId: providerId,
          imageUrl: 'u1',
          collectionId: 'c1',
        ),
      ];

      when(
        () => mockPortfolioRepo.getCollections(providerId),
      ).thenAnswer((_) async => collections);
      when(
        () => mockPortfolioRepo.getAllItems(providerId),
      ).thenAnswer((_) async => items);

      await controller.loadPortfolio(providerId);

      expect(controller.state.collections.length, 1);
      expect(controller.state.itemsByCollection['c1']?.length, 1);
      expect(controller.state.isLoading, false);
    });

    test('sets failure on error', () async {
      when(
        () => mockPortfolioRepo.getCollections(any()),
      ).thenThrow(Exception('DB error'));

      await controller.loadPortfolio(providerId);

      expect(controller.state.failure, isNotNull);
    });
  });

  group('createCollection', () {
    test('creates and adds to state', () async {
      final collection = const PortfolioCollection(
        id: 'c1',
        providerId: 'p1',
        title: 'New',
      );
      when(
        () => mockPortfolioRepo.createCollection(any()),
      ).thenAnswer((_) async => collection);

      await controller.createCollection(providerId: 'p1', title: 'New');

      expect(controller.state.collections.length, 1);
      expect(controller.state.collections.first.title, 'New');
    });

    test('notifies profile views after collection changes', () async {
      final changedProviderIds = <String>[];
      controller = PortfolioController(
        portfolioRepository: mockPortfolioRepo,
        mediaRepository: mockMediaRepo,
        onPortfolioChanged: changedProviderIds.add,
      );
      final collection = const PortfolioCollection(
        id: 'c1',
        providerId: 'p1',
        title: 'New',
      );
      when(
        () => mockPortfolioRepo.createCollection(any()),
      ).thenAnswer((_) async => collection);

      await controller.createCollection(providerId: 'p1', title: 'New');

      expect(changedProviderIds, ['p1']);
    });
  });

  group('addImageToCollection', () {
    test('uploads media and adds item to collection', () async {
      const providerId = 'p1';
      const collectionId = 'c1';
      final mockFile = File('image.jpg');
      final mediaFile = MediaFile(
        id: 'm1',
        ownerId: 'u1',
        entityType: MediaEntityType.portfolio,
        entityId: providerId,
        objectKey: 'key1',
        url: 'url1',
        mimeType: 'image/jpeg',
        sizeBytes: 100,
      );
      final item = const PortfolioItem(
        id: 'i1',
        providerId: providerId,
        imageUrl: 'url1',
        collectionId: collectionId,
      );

      when(
        () => mockMediaRepo.uploadMedia(
          entityType: MediaEntityType.portfolio,
          entityId: providerId,
          file: any(named: 'file'),
          fileName: any(named: 'fileName'),
          contentType: any(named: 'contentType'),
        ),
      ).thenAnswer((_) async => mediaFile);

      when(
        () => mockPortfolioRepo.addItemToCollection(
          providerId: providerId,
          collectionId: collectionId,
          imageUrl: 'url1',
          sortOrder: any(named: 'sortOrder'),
        ),
      ).thenAnswer((_) async => item);

      await controller.addImageToCollection(
        providerId: providerId,
        collectionId: collectionId,
        file: mockFile,
      );

      expect(controller.state.itemsByCollection[collectionId]?.length, 1);
      expect(controller.state.isUploading, false);
    });

    test('notifies profile views after image upload', () async {
      final changedProviderIds = <String>[];
      controller = PortfolioController(
        portfolioRepository: mockPortfolioRepo,
        mediaRepository: mockMediaRepo,
        onPortfolioChanged: changedProviderIds.add,
      );
      const providerId = 'p1';
      const collectionId = 'c1';
      final mockFile = File('image.jpg');
      final mediaFile = MediaFile(
        id: 'm1',
        ownerId: 'u1',
        entityType: MediaEntityType.portfolio,
        entityId: providerId,
        objectKey: 'key1',
        url: 'url1',
        mimeType: 'image/jpeg',
        sizeBytes: 100,
      );
      final item = const PortfolioItem(
        id: 'i1',
        providerId: providerId,
        imageUrl: 'url1',
        collectionId: collectionId,
      );

      when(
        () => mockMediaRepo.uploadMedia(
          entityType: MediaEntityType.portfolio,
          entityId: providerId,
          file: any(named: 'file'),
          fileName: any(named: 'fileName'),
          contentType: any(named: 'contentType'),
        ),
      ).thenAnswer((_) async => mediaFile);
      when(
        () => mockPortfolioRepo.addItemToCollection(
          providerId: providerId,
          collectionId: collectionId,
          imageUrl: 'url1',
          sortOrder: any(named: 'sortOrder'),
        ),
      ).thenAnswer((_) async => item);

      await controller.addImageToCollection(
        providerId: providerId,
        collectionId: collectionId,
        file: mockFile,
      );

      expect(changedProviderIds, ['p1']);
    });

    test('rolls back R2 upload on DB failure', () async {
      const providerId = 'p1';
      const collectionId = 'c1';
      final mockFile = File('image.jpg');
      final mediaFile = MediaFile(
        id: 'm1',
        ownerId: 'u1',
        entityType: MediaEntityType.portfolio,
        entityId: providerId,
        objectKey: 'key1',
        url: 'url1',
        mimeType: 'image/jpeg',
        sizeBytes: 100,
      );

      when(
        () => mockMediaRepo.uploadMedia(
          entityType: any(named: 'entityType'),
          entityId: any(named: 'entityId'),
          file: any(named: 'file'),
          fileName: any(named: 'fileName'),
          contentType: any(named: 'contentType'),
        ),
      ).thenAnswer((_) async => mediaFile);

      when(
        () => mockPortfolioRepo.addItemToCollection(
          providerId: any(named: 'providerId'),
          collectionId: any(named: 'collectionId'),
          imageUrl: any(named: 'imageUrl'),
          sortOrder: any(named: 'sortOrder'),
        ),
      ).thenThrow(Exception('DB error'));

      when(() => mockMediaRepo.deleteMedia(any())).thenAnswer((_) async => {});
      when(
        () => mockMediaRepo.deleteMediaFileRecord(any()),
      ).thenAnswer((_) async => {});

      await controller.addImageToCollection(
        providerId: providerId,
        collectionId: collectionId,
        file: mockFile,
      );

      verify(() => mockMediaRepo.deleteMedia('key1')).called(1);
      verify(() => mockMediaRepo.deleteMediaFileRecord('key1')).called(1);
      expect(controller.state.failure, isNotNull);
    });
  });

  group('deleteCollection', () {
    test('removes collection and its items from state', () async {
      const providerId = 'p1';
      const collectionId = 'c1';

      final collections = [
        const PortfolioCollection(
          id: collectionId,
          providerId: providerId,
          title: 'Test',
        ),
      ];
      final items = [
        const PortfolioItem(
          id: 'i1',
          providerId: providerId,
          imageUrl: 'u1',
          collectionId: collectionId,
        ),
      ];

      when(
        () => mockPortfolioRepo.getCollections(providerId),
      ).thenAnswer((_) async => collections);
      when(
        () => mockPortfolioRepo.getAllItems(providerId),
      ).thenAnswer((_) async => items);
      await controller.loadPortfolio(providerId);

      when(
        () => mockPortfolioRepo.deleteCollection(collectionId),
      ).thenAnswer((_) async => {});
      when(
        () => mockMediaRepo.getMediaForEntity(
          MediaEntityType.portfolio,
          providerId,
        ),
      ).thenAnswer((_) async => []);

      await controller.deleteCollection(collectionId);

      expect(controller.state.collections, isEmpty);
      expect(
        controller.state.itemsByCollection.containsKey(collectionId),
        false,
      );
    });
  });
}
