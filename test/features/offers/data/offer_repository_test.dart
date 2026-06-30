import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/offers/data/offer_repository.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/offers/domain/offer_status.dart';

import '../../../helpers/supabase_mocks.dart';

void main() {
  late OfferRepository repository;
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
    repository = OfferRepository(mockSupabase, mockNotificationRepo);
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
        () => mockSupabase.rpc('accept_offer', params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder({...tOfferMap, 'status': 'accepted'}));

      final result = await repository.acceptOffer('offer-1');

      verify(
        () =>
            mockSupabase.rpc('accept_offer', params: {'p_offer_id': 'offer-1'}),
      ).called(1);
      expect(result.id, 'offer-1');
      expect(result.status, OfferStatus.accepted);
    });

    test(
      'resolves provider profil_id and dispatches offer_accepted notification',
      () async {
        final acceptedMap = {...tOfferMap, 'status': 'accepted'};
        when(
          () => mockSupabase.rpc(any(), params: any(named: 'params')),
        ).thenAnswer((inv) {
          final fn = inv.positionalArguments[0] as String;
          if (fn == 'get_profile_id_for_provider') {
            return FakeRpcBuilder('profile-xyz');
          }
          return FakeRpcBuilder(acceptedMap);
        });

        when(
          () => mockNotificationRepo.dispatchNotification(
            recipientProfileId: any(named: 'recipientProfileId'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            data: any(named: 'data'),
          ),
        ).thenAnswer((_) async {});

        await repository.acceptOffer('offer-1');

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
            title: 'Teklif Kabul Edildi',
            body: 'Teklifiniz musteri tarafindan kabul edildi.',
            data: any(named: 'data'),
          ),
        ).called(1);
      },
    );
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

    test('parses provider info from joined provider profile', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([
        {
          ...tOfferMap,
          'provider_profiles': {
            'id': 'prov-1',
            'title': 'Ahmet Usta',
            'avg_rating': 4.8,
            'total_reviews': 12,
            'profile': {
              'full_name': 'Ahmet Yılmaz',
              'avatar_url': 'https://cdn.example.com/avatar.jpg',
              'city': 'İstanbul',
              'district': 'Kadıköy',
              'phone': '5321234567',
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

      final result = await repository.getOffersForJob('job-1');

      expect(result, hasLength(1));
      expect(result.first.providerInfo, isNotNull);
      expect(result.first.providerInfo!.providerId, 'prov-1');
      expect(result.first.providerInfo!.title, 'Ahmet Usta');
      expect(result.first.providerInfo!.fullName, 'Ahmet Yılmaz');
      expect(result.first.providerInfo!.avgRating, 4.8);
      expect(result.first.providerInfo!.totalReviews, 12);
      expect(result.first.providerInfo!.city, 'İstanbul');
      expect(result.first.providerInfo!.district, 'Kadıköy');
      expect(result.first.providerInfo!.avatarUrl, contains('avatar.jpg'));
      expect(result.first.providerInfo!.phone, '5321234567');
    });
  });

  group('getProviderOfferForJob', () {
    test('returns the latest offer for the job-provider pair', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tOfferMap], state);
      when(
        () => mockSupabase.from('offers'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final result = await repository.getProviderOfferForJob(
        jobId: 'job-1',
        providerId: 'prov-1',
      );

      expect(state.eqFilters['job_id'], 'job-1');
      expect(state.eqFilters['provider_id'], 'prov-1');
      expect(state.orderBy, 'created_at');
      expect(state.orderAscending, isFalse);
      expect(state.limitCount, 1);
      expect(result, isNotNull);
      expect(result!.id, 'offer-1');
    });
  });
}
