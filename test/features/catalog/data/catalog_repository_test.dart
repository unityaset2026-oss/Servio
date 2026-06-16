import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/catalog/data/catalog_repository.dart';
import 'package:servio/features/catalog/domain/category.dart';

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

class FakePostgrestBuilder extends Fake
    implements
        PostgrestFilterBuilder<List<Map<String, dynamic>>>,
        PostgrestTransformBuilder<List<Map<String, dynamic>>> {
  FakePostgrestBuilder(this._data, this.state);
  final List<Map<String, dynamic>> _data;
  final BuilderState state;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(String column, Object value) {
    state.calls.add('eq');
    state.eqFilters[column] = value;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> order(String column,
      {bool ascending = false, bool nullsFirst = false, String? referencedTable}) {
    state.calls.add('order');
    state.orderBy = column;
    state.orderAscending = ascending;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> range(int from, int to,
      {String? referencedTable}) {
    state.calls.add('range');
    state.rangeFrom = from;
    state.rangeTo = to;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> select([String columns = '*']) {
    state.calls.add('select');
    return this;
  }

  @override
  Future<U> then<U>(FutureOr<U> Function(List<Map<String, dynamic>>) onValue,
      {Function? onError}) {
    return Future.value(onValue(_data));
  }
}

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
