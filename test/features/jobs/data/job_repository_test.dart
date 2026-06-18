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
    'created_at': '2026-06-10T12:00:00Z',
    'updated_at': '2026-06-10T12:00:00Z',
  };

  group('getCustomerJobs', () {
    test('calls select with correct filters and ordering', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tJobMap], state);
      when(() => mockSupabase.from('jobs')).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any())).thenAnswer((_) => fakeBuilder);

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
}
