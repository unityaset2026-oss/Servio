import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/favorites/data/favorite_provider_repository.dart';
import 'package:servio/features/favorites/presentation/controllers/favorite_providers.dart';

class MockFavoriteProviderRepository extends Mock
    implements FavoriteProviderRepository {}

void main() {
  late FavoriteToggleController controller;
  late MockFavoriteProviderRepository mockRepository;

  setUp(() {
    mockRepository = MockFavoriteProviderRepository();
    controller = FavoriteToggleController(mockRepository, 'cust-1', 'prov-1');
  });

  group('FavoriteToggleController', () {
    test('initial state is null', () {
      expect(controller.state, isNull);
    });

    test('check sets state to true when favorite exists', () async {
      when(
        () => mockRepository.isFavorite(
          customerId: 'cust-1',
          providerId: 'prov-1',
        ),
      ).thenAnswer((_) async => true);

      await controller.check();

      expect(controller.state, isTrue);
    });

    test('check sets state to false when favorite does not exist', () async {
      when(
        () => mockRepository.isFavorite(
          customerId: 'cust-1',
          providerId: 'prov-1',
        ),
      ).thenAnswer((_) async => false);

      await controller.check();

      expect(controller.state, isFalse);
    });

    test('check sets state to false when repository fails', () async {
      when(
        () => mockRepository.isFavorite(
          customerId: 'cust-1',
          providerId: 'prov-1',
        ),
      ).thenThrow(
        const RepositoryException(RepositoryFailureType.permission, 'Denied'),
      );

      await controller.check();

      expect(controller.state, isFalse);
    });

    test('toggle adds favorite when not favorited', () async {
      // Set initial state
      when(
        () => mockRepository.isFavorite(
          customerId: 'cust-1',
          providerId: 'prov-1',
        ),
      ).thenAnswer((_) async => false);
      await controller.check();
      expect(controller.state, isFalse);

      when(
        () => mockRepository.addFavorite(
          customerId: 'cust-1',
          providerId: 'prov-1',
        ),
      ).thenAnswer((_) async {});

      await controller.toggle();

      expect(controller.state, isTrue);
      verify(
        () => mockRepository.addFavorite(
          customerId: 'cust-1',
          providerId: 'prov-1',
        ),
      ).called(1);
    });

    test('toggle removes favorite when already favorited', () async {
      when(
        () => mockRepository.isFavorite(
          customerId: 'cust-1',
          providerId: 'prov-1',
        ),
      ).thenAnswer((_) async => true);
      await controller.check();
      expect(controller.state, isTrue);

      when(
        () => mockRepository.removeFavorite(
          customerId: 'cust-1',
          providerId: 'prov-1',
        ),
      ).thenAnswer((_) async {});

      await controller.toggle();

      expect(controller.state, isFalse);
      verify(
        () => mockRepository.removeFavorite(
          customerId: 'cust-1',
          providerId: 'prov-1',
        ),
      ).called(1);
    });

    test('toggle reverts on failure', () async {
      when(
        () => mockRepository.isFavorite(
          customerId: 'cust-1',
          providerId: 'prov-1',
        ),
      ).thenAnswer((_) async => true);
      await controller.check();

      when(
        () => mockRepository.removeFavorite(
          customerId: 'cust-1',
          providerId: 'prov-1',
        ),
      ).thenThrow(
        const RepositoryException(RepositoryFailureType.database, 'Error'),
      );

      await controller.toggle();

      // Should revert back to true
      expect(controller.state, isTrue);
    });
  });
}
