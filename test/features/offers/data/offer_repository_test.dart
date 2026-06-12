import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/offers/data/offer_repository.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/offers/domain/offer_status.dart';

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
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(
    String column,
    Object value,
  ) {
    state.calls.add('eq');
    state.eqFilters[column] = value;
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

class FakeRpcBuilder extends Fake implements PostgrestFilterBuilder<dynamic> {
  FakeRpcBuilder(this._data);
  final dynamic _data;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(dynamic) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue(_data));
  }
}

void main() {
  late OfferRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
    repository = OfferRepository(mockSupabase);
  });

  final tOfferMap = {
    'id': 'offer-1',
    'job_id': 'job-1',
    'provider_id': 'prov-1',
    'price': 150.0,
    'description': 'Test description',
    'estimated_duration': '1h',
    'status': 'pending',
    'created_at': '2026-06-11T10:00:00Z',
    'updated_at': '2026-06-11T10:00:00Z',
  };

  group('createOfferForJob', () {
    test('calls create_offer RPC with correct parameters', () async {
      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder(tOfferMap));

      final result = await repository.createOfferForJob(
        jobId: 'job-1',
        providerId: 'prov-1',
        price: 150.0,
        description: 'Test description',
        estimatedDuration: '1h',
      );

      verify(
        () => mockSupabase.rpc(
          'create_offer',
          params: {
            'p_job_id': 'job-1',
            'p_provider_id': 'prov-1',
            'p_price': 150.0,
            'p_description': 'Test description',
            'p_estimated_duration': '1h',
          },
        ),
      ).called(1);

      expect(result.id, 'offer-1');
      expect(result.price, 150.0);
    });
  });

  group('acceptOffer', () {
    test('calls accept_offer RPC with correct parameters', () async {
      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder({...tOfferMap, 'status': 'accepted'}));

      final result = await repository.acceptOffer('offer-1');

      verify(
        () =>
            mockSupabase.rpc('accept_offer', params: {'p_offer_id': 'offer-1'}),
      ).called(1);
      expect(result.id, 'offer-1');
      expect(result.status, OfferStatus.accepted);
    });
  });

  group('getProviderOffers', () {
    test('calls select with correct filters and ordering', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([
        {
          ...tOfferMap,
          'job': {
            'id': 'job-1',
            'customer_id': 'customer-1',
            'category_id': 'cat-1',
            'title': 'Kombi bakımı',
            'customer': {
              'id': 'customer-1',
              'phone': '5321234567',
              'email': 'customer@example.com',
              'full_name': 'Ayşe Yılmaz',
              'avatar_url': null,
              'role': 'customer',
              'customer_type': 'individual',
              'address': null,
              'preferred_category_ids': <String>[],
              'district': 'Kadıköy',
              'city': 'İstanbul',
              'latitude': null,
              'longitude': null,
              'is_active': true,
              'is_profile_completed': true,
              'created_at': null,
              'updated_at': null,
            },
          },
        },
      ], state);
      when(
        () => mockSupabase.from('offers'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final result = await repository.getProviderOffers('prov-1');

      verify(() => mockSupabase.from('offers')).called(1);
      verify(
        () => mockSupabaseQueryBuilder.select(
          'id, job_id, provider_id, price, description, estimated_duration, '
          'status, created_at, updated_at, '
          'job:jobs(*, customer:profiles!jobs_customer_id_fkey('
          'id, phone, email, full_name, avatar_url, role, customer_type, '
          'address, preferred_category_ids, district, city, latitude, '
          'longitude, is_active, is_profile_completed, created_at, updated_at'
          '))',
        ),
      ).called(1);

      expect(state.eqFilters['provider_id'], 'prov-1');
      expect(state.orderBy, 'created_at');
      expect(state.orderAscending, isFalse);
      expect(state.rangeFrom, 0);
      expect(state.rangeTo, 19);

      expect(result, isA<List<Offer>>());
      expect(result.length, 1);
      expect(result.first.id, 'offer-1');
      expect(result.first.job?.title, 'Kombi bakımı');
      expect(result.first.customerProfile?.fullName, 'Ayşe Yılmaz');
    });
  });

  group('getOffersForJob', () {
    test('calls select with job_id filter', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tOfferMap], state);
      when(
        () => mockSupabase.from('offers'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final result = await repository.getOffersForJob('job-1');

      verify(() => mockSupabase.from('offers')).called(1);
      expect(state.eqFilters['job_id'], 'job-1');
      expect(state.orderBy, 'created_at');
      expect(state.orderAscending, isFalse);
      expect(state.rangeFrom, 0);
      expect(state.rangeTo, 19);
      expect(result.length, 1);
      expect(result.first.jobId, 'job-1');
    });
  });
}
