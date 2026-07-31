import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/data/page_request.dart';
import 'package:servio/features/catalog/data/catalog_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../helpers/supabase_mocks.dart';

final tSearchResultMap = {
  'id': 'prov-1',
  'profile_id': 'prof-1',
  'title': 'Uzman Elektrikçi',
  'description': '10 yıllık deneyim',
  'avg_rating': 4.5,
  'total_reviews': 12,
  'total_jobs': 50,
  'is_available': true,
  'profile': {
    'full_name': 'Ahmet Usta',
    'avatar_url': 'https://example.com/avatar.jpg',
    'city': 'İstanbul',
    'district': 'Kadıköy',
  },
  'categories': {'name': 'Elektrik'},
};

void main() {
  late CatalogRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
    repository = CatalogRepository(mockSupabase);
    when(
      () => mockSupabase.rpc(
        'search_providers_ranked',
        params: any(named: 'params'),
      ),
    ).thenThrow(
      const PostgrestException(message: 'Function not found', code: 'PGRST202'),
    );
  });

  group('searchProviders', () {
    test('filters fallback results by text query across searchable fields', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([
        tSearchResultMap,
        {
          ...tSearchResultMap,
          'id': 'prov-2',
          'title': 'Boyacı',
          'description': 'Duvar boya hizmeti',
          'profile': {
            'full_name': 'Mehmet Usta',
            'avatar_url': null,
            'city': 'Ankara',
            'district': 'Çankaya',
          },
          'categories': {'name': 'Boya'},
        },
      ], state);
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final result = await repository.searchProviders(query: 'elektrik');

      expect(state.orFilter, isNull);
      expect(result, hasLength(1));
      expect(result.single.id, 'prov-1');
    });

    test('applies category filter', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(categoryId: 'cat-1');

      expect(state.eqFilters['category_id'], 'cat-1');
    });

    test('applies city and district filters', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(city: 'İstanbul', district: 'Kadıköy');

      expect(state.eqFilters['profile.city'], 'İstanbul');
      expect(state.eqFilters['profile.district'], 'Kadıköy');
    });

    test('applies minRating filter', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(minRating: 4.0);

      expect(state.gteColumn, 'avg_rating');
      expect(state.gteValue, 4.0);
    });

    test('sorts by rating descending by default', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      await repository.searchProviders();

      expect(state.orderBy, 'avg_rating');
      expect(state.orderAscending, isFalse);
    });

    test('sorts by total_reviews when sortBy is reviews', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(sortBy: 'reviews');

      expect(state.orderBy, 'total_reviews');
    });

    test('sorts by total_jobs when sortBy is jobs', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(sortBy: 'jobs');

      expect(state.orderBy, 'total_jobs');
    });

    test('applies pagination', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(
        page: const PageRequest(page: 1, pageSize: 10),
      );

      expect(state.rangeFrom, 10);
      expect(state.rangeTo, 19);
    });

    test('maps nested profiles and categories correctly', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final result = await repository.searchProviders();

      expect(result.length, 1);
      expect(result.first.id, 'prov-1');
      expect(result.first.title, 'Uzman Elektrikçi');
      expect(result.first.fullName, 'Ahmet Usta');
      expect(result.first.avatarUrl, 'https://example.com/avatar.jpg');
      expect(result.first.city, 'İstanbul');
      expect(result.first.district, 'Kadıköy');
      expect(result.first.categoryName, 'Elektrik');
      expect(result.first.avgRating, 4.5);
      expect(result.first.totalReviews, 12);
      expect(result.first.totalJobs, 50);
      expect(result.first.isAvailable, isTrue);
    });

    test('returns empty list when no results', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([], state);
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final result = await repository.searchProviders();

      expect(result, isEmpty);
    });

    test('ignores empty query string', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(query: '  ');

      expect(state.orFilter, isNull);
    });

    test('fallback only treats profile boost promotions as boosted', () async {
      final profileState = BuilderState();
      final promotionState = BuilderState();
      final portfolioState = BuilderState();
      final profileQueryBuilder = MockSupabaseQueryBuilder();
      final promotionQueryBuilder = MockSupabaseQueryBuilder();
      final portfolioQueryBuilder = MockSupabaseQueryBuilder();
      final profileBuilder = FakePostgrestBuilder([
        tSearchResultMap,
      ], profileState);
      final promotionBuilder = FakePostgrestBuilder([
        {'provider_id': 'prov-1', 'end_time': '2026-07-10T12:00:00Z'},
      ], promotionState);
      final portfolioBuilder = FakePostgrestBuilder([], portfolioState);

      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => profileQueryBuilder);
      when(
        () => profileQueryBuilder.select(any()),
      ).thenAnswer((_) => profileBuilder);
      when(
        () => mockSupabase.from('portfolio_items'),
      ).thenAnswer((_) => portfolioQueryBuilder);
      when(
        () => portfolioQueryBuilder.select(any()),
      ).thenAnswer((_) => portfolioBuilder);
      when(
        () => mockSupabase.from('provider_promotions'),
      ).thenAnswer((_) => promotionQueryBuilder);
      when(
        () => promotionQueryBuilder.select(any()),
      ).thenAnswer((_) => promotionBuilder);

      final result = await repository.searchProviders();

      expect(promotionState.eqFilters['promotion_type'], 'profile_boost');
      expect(result.single.isBoosted, isTrue);
    });
  });
}
