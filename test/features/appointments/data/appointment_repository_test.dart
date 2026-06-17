import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/appointments/data/appointment_repository.dart';
import 'package:servio/features/appointments/domain/appointment.dart';
import 'package:servio/features/appointments/domain/appointment_status.dart';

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

class FakeRpcBuilder extends Fake implements PostgrestFilterBuilder<dynamic> {
  FakeRpcBuilder(this._data);
  final dynamic _data;

  @override
  Future<U> then<U>(FutureOr<U> Function(dynamic) onValue, {Function? onError}) {
    return Future.value(onValue(_data));
  }
}

// ── Fake builders for .single() and .maybeSingle() chains ────────────────

/// Implements the builder chain: .select() → .eq() → .maybeSingle()
/// The first part (.select / .eq) works on List<Map> builder;
/// .maybeSingle() returns a Map? builder.
class FakeMaybeSingleChainBuilder extends Fake
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  FakeMaybeSingleChainBuilder(this._data);
  final Map<String, dynamic>? _data;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> select([String columns = '*']) {
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(String column, Object value) {
    return this;
  }

  @override
  PostgrestTransformBuilder<Map<String, dynamic>?> maybeSingle() {
    return FakeMaybeSingleResultBuilder(_data);
  }

  @override
  Future<U> then<U>(FutureOr<U> Function(List<Map<String, dynamic>>) onValue,
      {Function? onError}) {
    return Future.value(onValue(_data != null ? [_data!] : []));
  }
}

class FakeMaybeSingleResultBuilder extends Fake
    implements PostgrestTransformBuilder<Map<String, dynamic>?> {
  FakeMaybeSingleResultBuilder(this._data);
  final Map<String, dynamic>? _data;

  @override
  Future<U> then<U>(FutureOr<U> Function(Map<String, dynamic>?) onValue,
      {Function? onError}) {
    return Future.value(onValue(_data));
  }
}

/// Implements the builder returned by .insert() → .select() → .single()
class FakeInsertBuilder extends Fake
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  FakeInsertBuilder(this._data);
  final Map<String, dynamic> _data;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> select([String columns = '*']) {
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(String column, Object value) {
    return this;
  }

  @override
  PostgrestTransformBuilder<Map<String, dynamic>> single() {
    return FakeSingleResultBuilder(_data);
  }

  @override
  Future<U> then<U>(FutureOr<U> Function(List<Map<String, dynamic>>) onValue,
      {Function? onError}) {
    return Future.value(onValue([_data]));
  }
}

class FakeSingleResultBuilder extends Fake
    implements PostgrestTransformBuilder<Map<String, dynamic>> {
  FakeSingleResultBuilder(this._data);
  final Map<String, dynamic> _data;

  @override
  Future<U> then<U>(FutureOr<U> Function(Map<String, dynamic>) onValue,
      {Function? onError}) {
    return Future.value(onValue(_data));
  }
}

void main() {
  late AppointmentRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
    repository = AppointmentRepository(mockSupabase);
  });

  final tAppointmentMap = {
    'id': 'appt-1',
    'job_id': 'job-1',
    'offer_id': 'offer-1',
    'customer_id': 'cust-1',
    'provider_id': 'prov-1',
    'scheduled_at': '2026-06-15T14:00:00Z',
    'status': 'scheduled',
    'address': 'Test Address',
    'note': null,
    'created_at': '2026-06-10T12:00:00Z',
    'updated_at': '2026-06-10T12:00:00Z',
  };

  group('createAppointment', () {
    test('inserts appointment and returns parsed Appointment', () async {
      when(() => mockSupabase.from('appointments'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.insert(any()))
          .thenAnswer((_) => FakeInsertBuilder(tAppointmentMap));

      final appointment = Appointment.fromJson(tAppointmentMap);
      final result = await repository.createAppointment(appointment);

      verify(() => mockSupabase.from('appointments')).called(1);
      verify(() => mockSupabaseQueryBuilder.insert(any())).called(1);
      expect(result.id, 'appt-1');
      expect(result.jobId, 'job-1');
    });
  });

  group('createAppointmentForOffer', () {
    test('calls RPC with correct parameters', () async {
      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder(tAppointmentMap));

      final result = await repository.createAppointmentForOffer(
        offerId: 'offer-1',
        scheduledAt: DateTime(2026, 6, 15, 14),
        address: 'Test Address',
        note: 'Test note',
      );

      verify(
        () => mockSupabase.rpc(
          'create_appointment_for_offer',
          params: {
            'p_offer_id': 'offer-1',
            'p_scheduled_at': '2026-06-15T14:00:00.000',
            'p_address': 'Test Address',
            'p_note': 'Test note',
          },
        ),
      ).called(1);

      expect(result.id, 'appt-1');
    });
  });

  group('getAppointmentByJobId', () {
    test('returns appointment when found', () async {
      when(() => mockSupabase.from('appointments'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => FakeMaybeSingleChainBuilder(tAppointmentMap));

      final result = await repository.getAppointmentByJobId('job-1');

      verify(() => mockSupabase.from('appointments')).called(1);
      expect(result, isNotNull);
      expect(result!.id, 'appt-1');
      expect(result.jobId, 'job-1');
    });

    test('returns null when not found', () async {
      when(() => mockSupabase.from('appointments'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => FakeMaybeSingleChainBuilder(null));

      final result = await repository.getAppointmentByJobId('job-missing');

      expect(result, isNull);
    });
  });

  group('getCustomerAppointments', () {
    test('calls select with correct filters and ordering', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tAppointmentMap], state);
      when(() => mockSupabase.from('appointments')).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any())).thenAnswer((_) => fakeBuilder);

      final result = await repository.getCustomerAppointments('cust-1');

      verify(() => mockSupabase.from('appointments')).called(1);
      expect(state.eqFilters['customer_id'], 'cust-1');
      expect(state.orderBy, 'scheduled_at');
      expect(state.orderAscending, isTrue);
      expect(result.length, 1);
      expect(result.first.id, 'appt-1');
    });
  });

  group('getProviderAppointments', () {
    test('calls select with provider_id filter and ordering', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tAppointmentMap], state);
      when(() => mockSupabase.from('appointments'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final result = await repository.getProviderAppointments('prov-1');

      verify(() => mockSupabase.from('appointments')).called(1);
      expect(state.eqFilters['provider_id'], 'prov-1');
      expect(state.orderBy, 'scheduled_at');
      expect(state.orderAscending, isTrue);
      expect(result.length, 1);
      expect(result.first.id, 'appt-1');
    });
  });

  group('updateStatus', () {
    test('calls update_appointment_status RPC', () async {
      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer(
        (_) => FakeRpcBuilder({...tAppointmentMap, 'status': 'completed'}),
      );

      final result = await repository.updateStatus('appt-1', AppointmentStatus.completed);

      verify(
        () => mockSupabase.rpc(
          'update_appointment_status',
          params: {'p_appointment_id': 'appt-1', 'p_status': 'completed'},
        ),
      ).called(1);
      expect(result.status, AppointmentStatus.completed);
    });
  });
}
