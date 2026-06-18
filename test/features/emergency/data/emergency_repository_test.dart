import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/emergency/data/emergency_repository.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

/// Fake PostgrestFilterBuilder that resolves to [data] when awaited.
class _FakeRpcBuilder extends Fake
    implements PostgrestFilterBuilder<dynamic> {
  _FakeRpcBuilder(this._data);
  final dynamic _data;

  @override
  Future<U> then<U>(FutureOr<U> Function(dynamic) onValue,
      {Function? onError}) {
    return Future.value(onValue(_data));
  }
}

void main() {
  late EmergencyRepository repository;
  late MockSupabaseClient mockSupabase;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    repository = EmergencyRepository(mockSupabase);
  });

  final tJobMap = {
    'id': 'job-1',
    'customer_id': 'cust-1',
    'category_id': 'cat-1',
    'title': 'Su borusu patladi',
    'description': 'Acil yardim',
    'image_urls': <String>[],
    'district': 'Beyoglu',
    'city': 'Istanbul',
    'address': 'Istiklal Cd.',
    'latitude': 41.0082,
    'longitude': 28.9784,
    'status': 'pending',
    'preferred_date': null,
    'budget_min': null,
    'budget_max': null,
    'is_urgent': true,
    'emergency_radius_km': 5.0,
    'live_location_enabled': true,
    'created_at': '2026-06-17T12:00:00Z',
    'updated_at': null,
  };

  group('EmergencyRepository', () {
    test('getNearbyEmergencyJobs calls RPC with correct params', () async {
      when(() => mockSupabase.rpc(
            'get_nearby_emergency_jobs',
            params: <String, dynamic>{
              'p_category_id': 'cat-1',
              'p_latitude': 41.0,
              'p_longitude': 29.0,
              'p_max_radius_km': 10.0,
              'p_city': 'Istanbul',
              'p_limit': 20,
            },
          )).thenAnswer((_) => _FakeRpcBuilder([tJobMap]));

      final jobs = await repository.getNearbyEmergencyJobs(
        categoryId: 'cat-1',
        latitude: 41.0,
        longitude: 29.0,
        maxRadiusKm: 10.0,
        city: 'Istanbul',
      );

      expect(jobs.length, 1);
      expect(jobs.first.id, 'job-1');
      expect(jobs.first.title, 'Su borusu patladi');
      expect(jobs.first.isUrgent, isTrue);
    });

    test('getNearbyEmergencyJobs returns empty list on null response',
        () async {
      when(() => mockSupabase.rpc(
            'get_nearby_emergency_jobs',
            params: any(named: 'params'),
          )).thenAnswer((_) => _FakeRpcBuilder(null));

      final jobs = await repository.getNearbyEmergencyJobs(
        categoryId: 'cat-1',
        latitude: 41.0,
        longitude: 29.0,
        maxRadiusKm: 10.0,
      );

      expect(jobs, isEmpty);
    });

    test('acceptEmergencyCall calls dedicated RPC', () async {
      when(() => mockSupabase.rpc(
            'accept_emergency_call',
            params: <String, dynamic>{
              'p_job_id': 'job-1',
              'p_provider_id': 'prov-1',
              'p_price': 500.0,
              'p_description': 'Acil kabul',
            },
          )).thenAnswer((_) => _FakeRpcBuilder({
            'offer': {'id': 'offer-1', 'status': 'accepted'},
            'job_id': 'job-1',
            'accepted': true,
          }));

      final result = await repository.acceptEmergencyCall(
        jobId: 'job-1',
        providerId: 'prov-1',
        price: 500.0,
        description: 'Acil kabul',
      );

      expect(result['accepted'], isTrue);
      expect(result['job_id'], 'job-1');
    });

    // streamEmergencyJob and streamLiveLocations return SupabaseStreamBuilder
    // instances. Their full behaviour (streaming, error handling) is tested
    // via integration and controller-level tests.
  });
}
