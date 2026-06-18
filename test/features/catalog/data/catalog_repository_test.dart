import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/catalog/data/catalog_repository.dart';
import '../../../helpers/supabase_mocks.dart';

void main() {
  late CatalogRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
    repository = CatalogRepository(mockSupabase);
  });

  final tCategoryMap = {
    'id': 'cat-1',
    'name': 'Elektrik',
    'slug': 'elektrik',
    'icon': 'electric',
    'parent_id': null,
    'sort_order': 0,
    'is_active': true,
    'created_at': '2026-06-10T12:00:00Z',
  };

  group('getCategories', () {
    test('calls select with active filter and ordering', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tCategoryMap], state);
      when(() => mockSupabase.from('categories')).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any())).thenAnswer((_) => fakeBuilder);

      final result = await repository.getCategories();

      verify(() => mockSupabase.from('categories')).called(1);
      expect(state.eqFilters['is_active'], true);
      expect(state.orderBy, 'sort_order');
      expect(state.orderAscending, isTrue);
      expect(result.length, 1);
      expect(result.first.id, 'cat-1');
      expect(result.first.name, 'Elektrik');
    });

    test('when onlyActive is false, does not add active filter', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tCategoryMap], state);
      when(() => mockSupabase.from('categories')).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any())).thenAnswer((_) => fakeBuilder);

      await repository.getCategories(onlyActive: false);

      expect(state.eqFilters, isEmpty);
    });
  });
}
