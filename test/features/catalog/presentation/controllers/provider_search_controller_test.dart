import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/catalog/data/catalog_repository.dart';
import 'package:servio/features/catalog/domain/provider_search_result.dart';
import 'package:servio/features/catalog/presentation/controllers/catalog_providers.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  late ProviderSearchController controller;
  late MockCatalogRepository mockRepository;

  setUp(() {
    mockRepository = MockCatalogRepository();
    controller = ProviderSearchController(mockRepository);
  });

  final tResult = ProviderSearchResult(
    id: 'prov-1',
    fullName: 'Ahmet Usta',
    title: 'Elektrikçi',
    avgRating: 4.5,
    totalReviews: 10,
    totalJobs: 30,
    categoryName: 'Elektrik',
    city: 'İstanbul',
  );

  group('ProviderSearchController', () {
    test('initial state', () {
      expect(controller.state.isLoading, isFalse);
      expect(controller.state.results, isEmpty);
      expect(controller.state.failure, isNull);
    });

    test('search success', () async {
      when(
        () => mockRepository.searchProviders(
          query: any(named: 'query'),
          categoryId: any(named: 'categoryId'),
          city: any(named: 'city'),
          district: any(named: 'district'),
          minRating: any(named: 'minRating'),
          sortBy: any(named: 'sortBy'),
        ),
      ).thenAnswer((_) async => [tResult]);

      await controller.search(const ProviderSearchFilters(query: 'elektrik'));

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.results.length, 1);
      expect(controller.state.results.first.id, 'prov-1');
      expect(controller.state.failure, isNull);
    });

    test('search failure', () async {
      const exception = RepositoryException(
        RepositoryFailureType.database,
        'Error',
      );
      when(
        () => mockRepository.searchProviders(
          query: any(named: 'query'),
          categoryId: any(named: 'categoryId'),
          city: any(named: 'city'),
          district: any(named: 'district'),
          minRating: any(named: 'minRating'),
          sortBy: any(named: 'sortBy'),
        ),
      ).thenThrow(exception);

      await controller.search(const ProviderSearchFilters());

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.results, isEmpty);
      expect(controller.state.failure, exception);
    });

    test('search sets loading state', () async {
      when(
        () => mockRepository.searchProviders(
          query: any(named: 'query'),
          categoryId: any(named: 'categoryId'),
          city: any(named: 'city'),
          district: any(named: 'district'),
          minRating: any(named: 'minRating'),
          sortBy: any(named: 'sortBy'),
        ),
      ).thenAnswer((_) async => []);

      final future = controller.search(const ProviderSearchFilters());
      expect(controller.state.isLoading, isTrue);

      await future;
      expect(controller.state.isLoading, isFalse);
    });
  });

  group('ProviderSearchFilters', () {
    test('hasActiveFilters when filters are set', () {
      const filters = ProviderSearchFilters(
        categoryId: 'cat-1',
        minRating: 4.0,
      );
      expect(filters.hasActiveFilters, isTrue);
    });

    test('hasActiveFilters false with only query', () {
      const filters = ProviderSearchFilters(query: 'test');
      expect(filters.hasActiveFilters, isFalse);
    });

    test('copyWith preserves existing values', () {
      const filters = ProviderSearchFilters(city: 'İstanbul');
      final updated = filters.copyWith(query: 'test');
      expect(updated.query, 'test');
      expect(updated.city, 'İstanbul');
    });

    test('copyWith clears values', () {
      const filters = ProviderSearchFilters(city: 'İstanbul');
      final updated = filters.copyWith(clearCity: true);
      expect(updated.city, isNull);
    });
  });
}
