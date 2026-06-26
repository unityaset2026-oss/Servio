import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/catalog/data/catalog_repository.dart';
import 'package:servio/features/catalog/presentation/controllers/catalog_providers.dart';
import 'package:servio/features/catalog/presentation/screens/provider_search_screen.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  testWidgets('ProviderSearchScreen applies initial category filter', (
    tester,
  ) async {
    final repository = MockCatalogRepository();
    when(
      () => repository.searchProviders(
        query: any(named: 'query'),
        categoryId: any(named: 'categoryId'),
        city: any(named: 'city'),
        district: any(named: 'district'),
        minRating: any(named: 'minRating'),
        sortBy: any(named: 'sortBy'),
      ),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [catalogRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(
          home: Scaffold(
            body: ProviderSearchScreen(initialCategoryId: 'cat-1'),
          ),
        ),
      ),
    );
    await tester.pump();

    verify(
      () => repository.searchProviders(
        query: null,
        categoryId: 'cat-1',
        city: null,
        district: null,
        minRating: null,
        sortBy: 'rating',
      ),
    ).called(1);
  });
}
