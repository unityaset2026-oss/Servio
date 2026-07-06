import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/appointments/data/appointment_repository.dart';
import 'package:servio/features/appointments/domain/appointment.dart';
import 'package:servio/features/appointments/domain/appointment_status.dart';

import '../../../helpers/supabase_mocks.dart';

// ── Fake builders for .single() and .maybeSingle() chains ────────────────

/// Implements the builder chain: .select() → .eq() → .maybeSingle()
/// The first part (.select / .eq) works on List<Map> builder;
/// .maybeSingle() returns a Map? builder.
class FakeMaybeSingleChainBuilder extends Fake
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  FakeMaybeSingleChainBuilder(this._data);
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
  PostgrestTransformBuilder<Map<String, dynamic>?> maybeSingle() {
    return FakeMaybeSingleResultBuilder(_data);
  }

  @override
  Future<U> then<U>(
    FutureOr<U> Function(List<Map<String, dynamic>>) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue(_data != null ? [_data] : []));
  }
}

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

/// Implements the builder returned by .insert() → .select() → .single()
class FakeInsertBuilder extends Fake
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  FakeInsertBuilder(this._data);
  final Map<String, dynamic> _data;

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

  @override
  Future<U> then<U>(
    FutureOr<U> Function(List<Map<String, dynamic>>) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue([_data]));
  }
}

void main() {
  late AppointmentRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;
  late MockNotificationRepository mockNotificationRepo;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
    mockNotificationRepo = MockNotificationRepository();
    repository = AppointmentRepository(mockSupabase, mockNotificationRepo);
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
      when(
        () => mockSupabase.from('appointments'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.insert(any()),
      ).thenAnswer((_) => FakeInsertBuilder(tAppointmentMap));

      final appointment = Appointment.fromJson(tAppointmentMap);
      final result = await repository.createAppointment(appointment);

      verify(() => mockSupabase.from('appointments')).called(1);
      verify(() => mockSupabaseQueryBuilder.insert(any())).called(1);
      expect(result.id, 'appt-1');
      expect(result.jobId, 'job-1');
    });

    test(
      'resolves provider profile_id and dispatches appointment_created notification',
      () async {
        when(
          () => mockSupabase.from('appointments'),
        ).thenAnswer((_) => mockSupabaseQueryBuilder);
        when(
          () => mockSupabaseQueryBuilder.insert(any()),
        ).thenAnswer((_) => FakeInsertBuilder(tAppointmentMap));

        when(
          () => mockSupabase.rpc(any(), params: any(named: 'params')),
        ).thenAnswer((inv) {
          final fn = inv.positionalArguments[0] as String;
          if (fn == 'get_profile_id_for_provider') {
            return FakeRpcBuilder('profile-xyz');
          }
          return FakeRpcBuilder(tAppointmentMap);
        });

        when(
          () => mockNotificationRepo.dispatchNotification(
            recipientProfileId: any(named: 'recipientProfileId'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            data: any(named: 'data'),
          ),
        ).thenAnswer((_) async {});

        final appointment = Appointment.fromJson(tAppointmentMap);
        await repository.createAppointment(appointment);

        // Flush microtasks so the fire-and-forget dispatch completes
        await Future.microtask(() {});

        // Verify provider profile id resolution was attempted
        verify(
          () => mockSupabase.rpc(
            'get_profile_id_for_provider',
            params: any(named: 'params'),
          ),
        ).called(1);

        // Verify notification was dispatched
        verify(
          () => mockNotificationRepo.dispatchNotification(
            recipientProfileId: any(named: 'recipientProfileId'),
            title: 'Yeni Randevu',
            body: 'Yeni bir randevu oluşturuldu.',
            data: any(named: 'data'),
          ),
        ).called(1);
      },
    );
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

    test(
      'resolves provider profile_id and dispatches appointment_created notification',
      () async {
        when(
          () => mockSupabase.rpc(any(), params: any(named: 'params')),
        ).thenAnswer((inv) {
          final fn = inv.positionalArguments[0] as String;
          if (fn == 'get_profile_id_for_provider') {
            return FakeRpcBuilder('profile-xyz');
          }
          return FakeRpcBuilder(tAppointmentMap);
        });

        when(
          () => mockNotificationRepo.dispatchNotification(
            recipientProfileId: any(named: 'recipientProfileId'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            data: any(named: 'data'),
          ),
        ).thenAnswer((_) async {});

        await repository.createAppointmentForOffer(
          offerId: 'offer-1',
          scheduledAt: DateTime(2026, 6, 15, 14),
          address: 'Test Address',
          note: 'Test note',
        );

        // Flush microtasks so the fire-and-forget dispatch completes
        await Future.microtask(() {});

        // Verify provider profile id resolution was attempted
        verify(
          () => mockSupabase.rpc(
            'get_profile_id_for_provider',
            params: any(named: 'params'),
          ),
        ).called(1);

        // Verify notification was dispatched
        verify(
          () => mockNotificationRepo.dispatchNotification(
            recipientProfileId: any(named: 'recipientProfileId'),
            title: 'Yeni Randevu',
            body: 'Yeni bir randevu oluşturuldu.',
            data: any(named: 'data'),
          ),
        ).called(1);
      },
    );
  });

  group('getAppointmentByJobId', () {
    test('returns appointment when found', () async {
      when(
        () => mockSupabase.from('appointments'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => FakeMaybeSingleChainBuilder(tAppointmentMap));

      final result = await repository.getAppointmentByJobId('job-1');

      verify(() => mockSupabase.from('appointments')).called(1);
      expect(result, isNotNull);
      expect(result!.id, 'appt-1');
      expect(result.jobId, 'job-1');
    });

    test('returns null when not found', () async {
      when(
        () => mockSupabase.from('appointments'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => FakeMaybeSingleChainBuilder(null));

      final result = await repository.getAppointmentByJobId('job-missing');

      expect(result, isNull);
    });
  });

  group('getCustomerAppointments', () {
    test('calls select with correct filters and ordering', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tAppointmentMap], state);
      when(
        () => mockSupabase.from('appointments'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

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
      when(
        () => mockSupabase.from('appointments'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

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

      final result = await repository.updateStatus(
        'appt-1',
        AppointmentStatus.completed,
      );

      verify(
        () => mockSupabase.rpc(
          'update_appointment_status',
          params: {'p_appointment_id': 'appt-1', 'p_status': 'completed'},
        ),
      ).called(1);
      expect(result.status, AppointmentStatus.completed);
    });

    test(
      'dispatches appointment_updated notification to customer on status change',
      () async {
        final completedMap = {...tAppointmentMap, 'status': 'completed'};
        when(
          () => mockSupabase.rpc(any(), params: any(named: 'params')),
        ).thenAnswer((_) => FakeRpcBuilder(completedMap));
        when(
          () => mockNotificationRepo.dispatchNotification(
            recipientProfileId: any(named: 'recipientProfileId'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            data: any(named: 'data'),
          ),
        ).thenAnswer((_) async {});

        await repository.updateStatus('appt-1', AppointmentStatus.completed);

        verify(
          () => mockNotificationRepo.dispatchNotification(
            recipientProfileId: 'cust-1',
            title: 'Randevu Güncellendi',
            body: 'Randevu durumu "tamamlandı" olarak güncellendi.',
            data: {
              'type': 'appointment_updated',
              'appointment_id': 'appt-1',
              'job_id': 'job-1',
              'offer_id': 'offer-1',
              'status': 'completed',
            },
          ),
        ).called(1);
      },
    );
  });
}
