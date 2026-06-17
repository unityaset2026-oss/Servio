import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/core/data/page_request.dart';
import 'package:servio/features/catalog/data/catalog_repository.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class BuilderState {
  final List<String> calls = [];
  final Map<String, dynamic> eqFilters = {};
  String? orFilter;
  double? gteValue;
  String? gteColumn;
  String? orderBy;
  bool? orderAscending;
  int? rangeFrom;
  int? rangeTo;
}

class FakePostgrestBuilder extends Fake
    implements
        PostgrestFilterBuilder<List<Map<String, dynamic>>>,
        PostgrestTransformBuilder<List<Map<String, dynamic>>> {
  FakePostgrestBuilder(this._data, this.state);
  final List<Map<String, dynamic>> _data;
  final BuilderState? state;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(
    String column,
    Object value,
  ) {
    state?.calls.add('eq');
    state?.eqFilters[column] = value;
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> or(String filter, {String? referencedTable}) {
    state?.calls.add('or');
    state?.orFilter = filter;
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> gte(String column, Object value) {
    state?.calls.add('gte');
    state?.gteColumn = column;
    state?.gteValue = value as double?;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    state?.calls.add('order');
    state?.orderBy = column;
    state?.orderAscending = ascending;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> range(
    int from,
    int to, {
    String? referencedTable,
  }) {
    state?.calls.add('range');
    state?.rangeFrom = from;
    state?.rangeTo = to;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> select([
    String columns = '*',
  ]) {
    state?.calls.add('select');
    return this;
  }

  @override
  Future<U> then<U>(
    FutureOr<U> Function(List<Map<String, dynamic>>) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue(_data));
  }
}

final tSearchResultMap = {
  'id': 'prov-1',
  'profile_id': 'prof-1',
  'title': 'Uzman Elektrikçi',
  'description': '10 yıllık deneyim',
  'avg_rating': 4.5,
  'total_reviews': 12,
  'total_jobs': 50,
  'is_available': true,
  'profiles': {
    'full_name': 'Ahmet Usta',
    'avatar_url': 'https://example.com/avatar.jpg',
    'city': 'İstanbul',
    'district': 'Kadıköy',
  },
  'categories': {
    'name': 'Elektrik',
  },
};

void main() {
  late CatalogRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
    repository = CatalogRepository(mockSupabase);
  });

  group('searchProviders', () {
    test('applies text query filter using or', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(() => mockSupabase.from('provider_profiles'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(query: 'elektrik');

      expect(state.orFilter, 'title.ilike.%elektrik%,description.ilike.%elektrik%');
    });

    test('applies category filter', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(() => mockSupabase.from('provider_profiles'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(categoryId: 'cat-1');

      expect(state.eqFilters['category_id'], 'cat-1');
    });

    test('applies city and district filters', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(() => mockSupabase.from('provider_profiles'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(city: 'İstanbul', district: 'Kadıköy');

      expect(state.eqFilters['profiles.city'], 'İstanbul');
      expect(state.eqFilters['profiles.district'], 'Kadıköy');
    });

    test('applies minRating filter', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(() => mockSupabase.from('provider_profiles'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(minRating: 4.0);

      expect(state.gteColumn, 'avg_rating');
      expect(state.gteValue, 4.0);
    });

    test('sorts by rating descending by default', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(() => mockSupabase.from('provider_profiles'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      await repository.searchProviders();

      expect(state.orderBy, 'avg_rating');
      expect(state.orderAscending, isFalse);
    });

    test('sorts by total_reviews when sortBy is reviews', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(() => mockSupabase.from('provider_profiles'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(sortBy: 'reviews');

      expect(state.orderBy, 'total_reviews');
    });

    test('sorts by total_jobs when sortBy is jobs', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(() => mockSupabase.from('provider_profiles'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(sortBy: 'jobs');

      expect(state.orderBy, 'total_jobs');
    });

    test('applies pagination', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(() => mockSupabase.from('provider_profiles'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(
        page: const PageRequest(page: 1, pageSize: 10),
      );

      expect(state.rangeFrom, 10);
      expect(state.rangeTo, 19);
    });

    test('maps nested profiles and categories correctly', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(() => mockSupabase.from('provider_profiles'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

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
      when(() => mockSupabase.from('provider_profiles'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final result = await repository.searchProviders();

      expect(result, isEmpty);
    });

    test('ignores empty query string', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tSearchResultMap], state);
      when(() => mockSupabase.from('provider_profiles'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      await repository.searchProviders(query: '  ');

      expect(state.orFilter, isNull);
    });
  });
}
