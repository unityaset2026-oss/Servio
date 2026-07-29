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

  final tProviderMap = {
    'id': 'provider-1',
    'profile_id': 'profile-1',
    'title': 'Elektrik Ustası',
    'description': 'Acil elektrik işleri',
    'avg_rating': 4.8,
    'total_reviews': 12,
    'total_jobs': 34,
    'is_available': true,
    'profile': {
      'full_name': 'Ali Usta',
      'phone': '5321234567',
      'avatar_url': null,
      'city': 'Istanbul',
      'district': 'Kadikoy',
      'latitude': 40.9903,
      'longitude': 29.0292,
    },
    'categories': {'name': 'Elektrik'},
    'is_boosted': true,
    'boost_end': '2026-07-02T12:00:00Z',
  };

  group('getCategories', () {
    test('calls select with active filter and ordering', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tCategoryMap], state);
      when(
        () => mockSupabase.from('categories'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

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
      when(
        () => mockSupabase.from('categories'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      await repository.getCategories(onlyActive: false);

      expect(state.eqFilters, isEmpty);
    });
  });

  group('searchProviders', () {
    test('uses ranked providers RPC with filters and pagination', () async {
      when(
        () => mockSupabase.rpc(
          'search_providers_ranked',
          params: any(named: 'params'),
        ),
      ).thenAnswer((_) => FakeRpcBuilder([tProviderMap]));

      final result = await repository.searchProviders(
        query: 'elektrik',
        categoryId: 'cat-1',
        city: 'Istanbul',
        district: 'Kadikoy',
        minRating: 4,
      );

      final captured =
          verify(
                () => mockSupabase.rpc(
                  'search_providers_ranked',
                  params: captureAny(named: 'params'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(captured['p_query'], 'elektrik');
      expect(captured['p_category_id'], 'cat-1');
      expect(captured['p_city'], 'Istanbul');
      expect(captured['p_district'], 'Kadikoy');
      expect(captured['p_min_rating'], 4);
      expect(captured['p_limit'], 20);
      expect(captured['p_offset'], 0);
      expect(result.single.id, 'provider-1');
      expect(result.single.isBoosted, isTrue);
      expect(result.single.latitude, 40.9903);
      expect(result.single.longitude, 29.0292);
    });

  });
}
