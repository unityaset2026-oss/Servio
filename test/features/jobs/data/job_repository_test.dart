import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/jobs/data/job_repository.dart';
import '../../../helpers/supabase_mocks.dart';

void main() {
  late JobRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
    repository = JobRepository(mockSupabase);
  });

  final tJobMap = {
    'id': 'job-1',
    'customer_id': 'cust-1',
    'category_id': 'cat-1',
    'title': 'Test Job',
    'description': 'Description',
    'image_urls': [],
    'district': 'Kadikoy',
    'city': 'Istanbul',
    'address': 'Test Address',
    'latitude': 41.0,
    'longitude': 29.0,
    'status': 'pending',
    'preferred_date': null,
    'budget_min': null,
    'budget_max': null,
    'is_urgent': false,
    'campaign_id': null,
    'created_at': '2026-06-10T12:00:00Z',
    'updated_at': '2026-06-10T12:00:00Z',
  };

  group('getCustomerJobs', () {
    test('calls select with correct filters and ordering', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tJobMap], state);
      when(
        () => mockSupabase.from('jobs'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final result = await repository.getCustomerJobs('cust-1');

      verify(() => mockSupabase.from('jobs')).called(1);
      expect(state.eqFilters['customer_id'], 'cust-1');
      expect(state.orderBy, 'created_at');
      expect(state.orderAscending, isFalse);
      expect(state.rangeFrom, 0);
      expect(result.length, 1);
      expect(result.first.id, 'job-1');
      expect(result.first.title, 'Test Job');
    });
  });

  group('getNearbyAvailableJobs', () {
    test('uses ranked available jobs RPC before legacy fallback', () async {
      when(
        () => mockSupabase.rpc(
          'get_ranked_available_jobs',
          params: any(named: 'params'),
        ),
      ).thenAnswer((_) => FakeRpcBuilder([tJobMap]));

      final result = await repository.getNearbyAvailableJobs(
        providerId: 'provider-1',
        categoryId: 'cat-1',
      );

      final captured =
          verify(
                () => mockSupabase.rpc(
                  'get_ranked_available_jobs',
                  params: captureAny(named: 'params'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(captured['p_provider_id'], 'provider-1');
      expect(captured['p_category_id'], 'cat-1');
      expect(captured['p_limit'], 20);
      expect(captured['p_offset'], 0);
      expect(result.single.id, 'job-1');
    });
  });

  group('getAvailableJobs', () {
    test('uses ranked available jobs RPC with provider context', () async {
      when(
        () => mockSupabase.rpc(
          'get_ranked_available_jobs',
          params: any(named: 'params'),
        ),
      ).thenAnswer((_) => FakeRpcBuilder([tJobMap]));

      final result = await repository.getAvailableJobs(
        providerId: 'provider-1',
        categoryId: 'cat-1',
        city: 'Istanbul',
        districts: const ['Kadikoy', 'Atasehir'],
        urgentOnly: true,
        budgetMin: 1000,
        budgetMax: 3000,
      );

      final captured =
          verify(
                () => mockSupabase.rpc(
                  'get_ranked_available_jobs',
                  params: captureAny(named: 'params'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(captured['p_provider_id'], 'provider-1');
      expect(captured['p_category_id'], 'cat-1');
      expect(captured['p_city'], 'Istanbul');
      expect(captured['p_districts'], ['Kadikoy', 'Atasehir']);
      expect(captured['p_urgent_only'], isTrue);
      expect(captured['p_budget_min'], 1000);
      expect(captured['p_budget_max'], 3000);
      expect(captured['p_limit'], 20);
      expect(captured['p_offset'], 0);
      expect(result.single.id, 'job-1');
    });
  });
}
