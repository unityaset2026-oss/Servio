import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servio/features/notifications/data/notification_repository.dart';

// ---------------------------------------------------------------------------
// Mock Supabase types
// ---------------------------------------------------------------------------

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class MockNotificationRepository extends Mock
    implements NotificationRepository {}

// ---------------------------------------------------------------------------
// State recording helper for Postgrest chain assertions
// ---------------------------------------------------------------------------

class BuilderState {
  final List<String> calls = [];
  final Map<String, dynamic> eqFilters = {};
  final Map<String, dynamic> neqFilters = {};
  String? orFilter;
  Object? gteValue;
  String? gteColumn;
  Object? gtValue;
  String? gtColumn;
  Object? lteValue;
  String? lteColumn;
  String? overlapsColumn;
  Object? overlapsValue;
  String? orderBy;
  bool? orderAscending;
  int? rangeFrom;
  int? rangeTo;
  int? limitCount;
  String? selectedColumns;
}

// ---------------------------------------------------------------------------
// Fake Postgrest builder chain
// ---------------------------------------------------------------------------

class FakePostgrestBuilder extends Fake
    implements
        PostgrestFilterBuilder<List<Map<String, dynamic>>>,
        PostgrestTransformBuilder<List<Map<String, dynamic>>> {
  FakePostgrestBuilder(this._data, this.state);
  final List<Map<String, dynamic>> _data;
  final BuilderState state;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(
    String column,
    Object value,
  ) {
    state.calls.add('eq');
    state.eqFilters[column] = value;
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> neq(
    String column,
    Object value,
  ) {
    state.calls.add('neq');
    state.neqFilters[column] = value;
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> or(
    String filter, {
    String? referencedTable,
  }) {
    state.calls.add('or');
    state.orFilter = filter;
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> inFilter(
    String column,
    List<Object?> values,
  ) {
    state.calls.add('inFilter');
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> overlaps(
    String column,
    Object value,
  ) {
    state.calls.add('overlaps');
    state.overlapsColumn = column;
    state.overlapsValue = value;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> limit(
    int count, {
    String? referencedTable,
  }) {
    state.calls.add('limit');
    state.limitCount = count;
    return this;
  }

  @override
  PostgrestTransformBuilder<Map<String, dynamic>?> maybeSingle() {
    return FakeMaybeSingleResultBuilder(_data.isNotEmpty ? _data.first : null);
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> gte(
    String column,
    Object value,
  ) {
    state.calls.add('gte');
    state.gteColumn = column;
    state.gteValue = value;
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> gt(
    String column,
    Object value,
  ) {
    state.calls.add('gt');
    state.gtColumn = column;
    state.gtValue = value;
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> lte(
    String column,
    Object value,
  ) {
    state.calls.add('lte');
    state.lteColumn = column;
    state.lteValue = value;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    state.calls.add('order');
    state.orderBy = column;
    state.orderAscending = ascending;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> range(
    int from,
    int to, {
    String? referencedTable,
  }) {
    state.calls.add('range');
    state.rangeFrom = from;
    state.rangeTo = to;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> select([
    String columns = '*',
  ]) {
    state.calls.add('select');
    state.selectedColumns = columns;
    return this;
  }

  /// Returns a single-row result builder (Map-typed) by taking the first
  /// element or null if the list is empty.
  @override
  PostgrestTransformBuilder<Map<String, dynamic>> single() {
    return FakeSingleResultBuilder(_data.isNotEmpty ? _data.first : null);
  }

  @override
  Future<U> then<U>(
    FutureOr<U> Function(List<Map<String, dynamic>>) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue(_data));
  }
}

// ---------------------------------------------------------------------------
// Fake maybe-single result chain: .maybeSingle() result (nullable Map-typed).
// ---------------------------------------------------------------------------

class FakeMaybeSingleResultBuilder extends Fake
    implements PostgrestTransformBuilder<Map<String, dynamic>?> {
  FakeMaybeSingleResultBuilder(this._data);
  final Map<String, dynamic>? _data;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(Map<String, dynamic>?) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue(_data));
  }
}

// ---------------------------------------------------------------------------
// Fake single-row result chain: .single() result part (Map-typed).
// ---------------------------------------------------------------------------

class FakeSingleResultBuilder extends Fake
    implements PostgrestTransformBuilder<Map<String, dynamic>> {
  FakeSingleResultBuilder(this._data);
  final Map<String, dynamic>? _data;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(Map<String, dynamic>) onValue, {
    Function? onError,
  }) {
    if (_data == null) throw Exception('No rows returned');
    return Future.value(onValue(_data));
  }
}

// ---------------------------------------------------------------------------
// Fake Postgrest RPC builder
// ---------------------------------------------------------------------------

class FakeRpcBuilder extends Fake implements PostgrestFilterBuilder<dynamic> {
  FakeRpcBuilder(this._response);
  final dynamic _response;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(dynamic) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue(_response));
  }
}
