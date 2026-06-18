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
  String? orFilter;
  double? gteValue;
  String? gteColumn;
  String? orderBy;
  bool? orderAscending;
  int? rangeFrom;
  int? rangeTo;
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
      String column, Object value) {
    state.calls.add('eq');
    state.eqFilters[column] = value;
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> or(
      String filter, {String? referencedTable}) {
    state.calls.add('or');
    state.orFilter = filter;
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> gte(
      String column, Object value) {
    state.calls.add('gte');
    state.gteColumn = column;
    state.gteValue = value as double?;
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
  PostgrestTransformBuilder<List<Map<String, dynamic>>> select(
      [String columns = '*']) {
    state.calls.add('select');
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

// ---------------------------------------------------------------------------
// Fake single-row result chain: .select() → .eq() → .single()
// Split into filter part (List-typed) and result part (Map-typed).
// ---------------------------------------------------------------------------

class FakeSingleFilterChain extends Fake
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  FakeSingleFilterChain(this._data);
  final Map<String, dynamic>? _data;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> select([
    String columns = '*',
  ]) {
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(
    String column,
    Object value,
  ) {
    return this;
  }

  @override
  PostgrestTransformBuilder<Map<String, dynamic>> single() {
    return FakeSingleResultBuilder(_data);
  }
}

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
