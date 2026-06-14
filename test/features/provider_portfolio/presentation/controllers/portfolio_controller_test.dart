import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/media/data/media_repository.dart';
import 'package:servio/features/media/domain/media_entity_type.dart';
import 'package:servio/features/media/domain/media_file.dart';
import 'package:servio/features/provider_portfolio/data/portfolio_repository.dart';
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
    registerFallbackValue(const PortfolioItem(id: '', providerId: '', imageUrl: '', sortOrder: 0));
  });

  setUp(() {
    mockPortfolioRepo = MockPortfolioRepository();
    mockMediaRepo = MockMediaRepository();
    controller = PortfolioController(
      portfolioRepository: mockPortfolioRepo,
      mediaRepository: mockMediaRepo,
    );
  });

  group('PortfolioController', () {
    const providerId = 'p1';

    test('uploadPortfolioImage performs rollback on repository failure', () async {
      final mockFile = File('image.jpg');
      final mediaFile = MediaFile(
        id: 'm1', ownerId: 'u1', entityType: MediaEntityType.portfolio,
        entityId: providerId, objectKey: 'key1', url: 'url1', mimeType: 'image/jpeg', sizeBytes: 100,
      );

      when(() => mockMediaRepo.uploadMedia(
        entityType: MediaEntityType.portfolio,
        entityId: providerId,
        file: any(named: 'file'),
        fileName: any(named: 'fileName'),
        contentType: any(named: 'contentType'),
      )).thenAnswer((_) async => mediaFile);

      when(() => mockPortfolioRepo.createPortfolioItem(any())).thenThrow(Exception('DB error'));
      when(() => mockMediaRepo.deleteMedia(any())).thenAnswer((_) async => {});
      when(() => mockMediaRepo.deleteMediaFileRecord(any())).thenAnswer((_) async => {});

      await controller.uploadPortfolioImage(providerId: providerId, file: mockFile);

      verify(() => mockMediaRepo.deleteMedia('key1')).called(1);
      verify(() => mockMediaRepo.deleteMediaFileRecord('key1')).called(1);
      expect(controller.state.failure, isNotNull);
    });

    test('deleteItem cleans up R2 storage', () async {
      final item = PortfolioItem(id: 'i1', providerId: providerId, imageUrl: 'url1', sortOrder: 0);
      final mediaFile = MediaFile(
        id: 'm1', ownerId: 'u1', entityType: MediaEntityType.portfolio,
        entityId: providerId, objectKey: 'key1', url: 'url1', mimeType: 'image/jpeg', sizeBytes: 100,
      );

      // Pre-populate state
      controller = PortfolioController(
        portfolioRepository: mockPortfolioRepo,
        mediaRepository: mockMediaRepo,
      );
      // Hack to inject state without complex mocking of load
      // Or just use the controller and add it via a successful upload first?
      // Better to mock the state or the deletion flow.

      // Actually, my deleteItem implementation first gets the item from state.items
      // So I need to make sure state has items.
      when(() => mockPortfolioRepo.getProviderPortfolio(providerId)).thenAnswer((_) async => [item]);
      await controller.loadPortfolio(providerId);

      when(() => mockPortfolioRepo.deletePortfolioItem('i1')).thenAnswer((_) async => {});
      when(() => mockMediaRepo.getMediaForEntity(MediaEntityType.portfolio, providerId))
          .thenAnswer((_) async => [mediaFile]);
      when(() => mockMediaRepo.deleteMedia('key1')).thenAnswer((_) async => {});
      when(() => mockMediaRepo.deleteMediaFileRecord('key1')).thenAnswer((_) async => {});

      await controller.deleteItem('i1');

      verify(() => mockPortfolioRepo.deletePortfolioItem('i1')).called(1);
      verify(() => mockMediaRepo.deleteMedia('key1')).called(1);
      verify(() => mockMediaRepo.deleteMediaFileRecord('key1')).called(1);
      expect(controller.state.items, isEmpty);
    });
  });
}
