import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/favorites/data/favorite_provider_repository.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class BuilderState {
  final List<String> calls = [];
  final Map<String, dynamic> eqFilters = {};
  String? orderBy;
  bool? orderAscending;
  int? rangeFrom;
  int? rangeTo;
}

class FakeSingleBuilder extends Fake
    implements PostgrestTransformBuilder<Map<String, dynamic>?> {
  FakeSingleBuilder(this._data);
  final Map<String, dynamic>? _data;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(Map<String, dynamic>?) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue(_data));
  }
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
  PostgrestTransformBuilder<Map<String, dynamic>?> maybeSingle() =>
      FakeSingleBuilder(_data.isEmpty ? null : _data.first);

  @override
  Future<U> then<U>(
    FutureOr<U> Function(List<Map<String, dynamic>>) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue(_data));
  }
}

void main() {
  late FavoriteProviderRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockBuilder = MockSupabaseQueryBuilder();
    repository = FavoriteProviderRepository(mockSupabase);
  });

  group('addFavorite', () {
    test('inserts favorite with correct data', () async {
      final fakeBuilder = FakePostgrestBuilder([], null);
      when(() => mockSupabase.from('favorite_providers'))
          .thenAnswer((_) => mockBuilder);
      when(() => mockBuilder.insert(any())).thenAnswer((_) => fakeBuilder);

      await repository.addFavorite(
        customerId: 'cust-1',
        providerId: 'prov-1',
      );

      verify(() => mockSupabase.from('favorite_providers')).called(1);
      verify(
        () => mockBuilder.insert({
          'customer_id': 'cust-1',
          'provider_id': 'prov-1',
        }),
      ).called(1);
    });
  });

  group('removeFavorite', () {
    test('deletes matching favorite with correct filters', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([], state);
      when(() => mockSupabase.from('favorite_providers'))
          .thenAnswer((_) => mockBuilder);
      when(() => mockBuilder.delete()).thenAnswer((_) => fakeBuilder);

      await repository.removeFavorite(
        customerId: 'cust-1',
        providerId: 'prov-1',
      );

      verify(() => mockSupabase.from('favorite_providers')).called(1);
      expect(state.eqFilters['customer_id'], 'cust-1');
      expect(state.eqFilters['provider_id'], 'prov-1');
    });
  });

  group('isFavorite', () {
    test('returns true when favorite exists', () async {
      when(() => mockSupabase.from('favorite_providers'))
          .thenAnswer((_) => mockBuilder);
      when(() => mockBuilder.select(any()))
          .thenAnswer((_) => FakePostgrestBuilder([
            {'id': 'fav-1'},
          ], null));

      final result = await repository.isFavorite(
        customerId: 'cust-1',
        providerId: 'prov-1',
      );

      expect(result, isTrue);
    });

    test('returns false when favorite does not exist', () async {
      when(() => mockSupabase.from('favorite_providers'))
          .thenAnswer((_) => mockBuilder);
      when(() => mockBuilder.select(any()))
          .thenAnswer((_) => FakePostgrestBuilder([], null));

      final result = await repository.isFavorite(
        customerId: 'cust-1',
        providerId: 'prov-1',
      );

      expect(result, isFalse);
    });
  });

  group('getFavorites', () {
    test('returns favorites list ordered by date', () async {
      final favoriteData = [
        {
          'id': 'fav-1',
          'customer_id': 'cust-1',
          'provider_id': 'prov-1',
          'created_at': '2026-06-10T12:00:00Z',
        },
        {
          'id': 'fav-2',
          'customer_id': 'cust-1',
          'provider_id': 'prov-2',
          'created_at': '2026-06-11T12:00:00Z',
        },
      ];

      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder(favoriteData, state);
      when(() => mockSupabase.from('favorite_providers'))
          .thenAnswer((_) => mockBuilder);
      when(() => mockBuilder.select(any())).thenAnswer((_) => fakeBuilder);

      final result = await repository.getFavorites('cust-1');

      expect(state.eqFilters['customer_id'], 'cust-1');
      expect(state.orderBy, 'created_at');
      expect(state.orderAscending, isFalse);
      expect(result.length, 2);
      expect(result.first.id, 'fav-1');
      expect(result.first.providerId, 'prov-1');
    });
  });
}
