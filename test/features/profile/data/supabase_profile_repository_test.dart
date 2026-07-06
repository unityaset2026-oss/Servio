import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servio/features/profile/data/supabase_profile_repository.dart';
import '../../../helpers/supabase_mocks.dart';

void main() {
  late MockSupabaseClient supabase;
  late MockSupabaseQueryBuilder profilesBuilder;
  late SupabaseProfileRepository repository;

  setUp(() {
    supabase = MockSupabaseClient();
    profilesBuilder = MockSupabaseQueryBuilder();
    repository = SupabaseProfileRepository(supabase);

    when(() => supabase.from('profiles')).thenAnswer((_) => profilesBuilder);
  });

  group('getCurrentProfile', () {
    test(
      'does not require customer rating columns for login redirect',
      () async {
        final state = BuilderState();
        final builder = FakePostgrestBuilder([
          {
            'id': 'user-1',
            'phone': '5551234567',
            'full_name': 'Test User',
            'role': 'customer',
            'is_active': true,
            'is_profile_completed': true,
          },
        ], state);

        when(() => profilesBuilder.select(any())).thenAnswer((_) => builder);

        final result = await repository.getCurrentProfile('user-1');

        expect(result.data?.id, 'user-1');
        expect(state.eqFilters['id'], 'user-1');
        expect(state.selectedColumns, isNot(contains('customer_avg_rating')));
        expect(
          state.selectedColumns,
          isNot(contains('customer_total_reviews')),
        );
      },
    );
  });

  group('getCustomerProfileStats', () {
    test(
      'returns job stats when customer rating columns are not migrated',
      () async {
        when(
          () => supabase.rpc(
            'get_customer_job_stats',
            params: {'customer_id': 'user-1'},
          ),
        ).thenAnswer(
          (_) => FakeRpcBuilder({'total': 3, 'completed': 2, 'cancelled': 1}),
        );
        when(() => profilesBuilder.select(any())).thenThrow(
          const PostgrestException(
            message: 'column profiles.customer_avg_rating does not exist',
            code: '42703',
          ),
        );

        final result = await repository.getCustomerProfileStats('user-1');

        expect(result.data?.totalJobs, 3);
        expect(result.data?.completedJobs, 2);
        expect(result.data?.activeJobs, 0);
        expect(result.data?.avgRating, 0);
        expect(result.data?.totalReviews, 0);
      },
    );
  });

  group('updatePreferredLanguage', () {
    test(
      'returns local profile when preferred language column is not migrated',
      () async {
        final state = BuilderState();
        final builder = FakePostgrestBuilder([
          {
            'id': 'user-1',
            'phone': '5551234567',
            'full_name': 'Test User',
            'role': 'customer',
            'is_active': true,
            'is_profile_completed': true,
          },
        ], state);

        when(() => profilesBuilder.update(any())).thenThrow(
          const PostgrestException(
            message:
                "Could not find the 'preferred_language' column of 'profiles' in the schema cache",
            details: 'Bad Request',
            code: 'PGRST204',
          ),
        );
        when(() => profilesBuilder.select(any())).thenAnswer((_) => builder);

        final result = await repository.updatePreferredLanguage(
          userId: 'user-1',
          languageCode: 'en',
        );

        expect(result.data?.preferredLanguage, 'en');
        expect(result.data?.isProfileCompleted, isTrue);
        expect(state.eqFilters['id'], 'user-1');
        expect(state.selectedColumns, isNot(contains('preferred_language')));
      },
    );
  });
}
