import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/srv_points/data/campaign_repository.dart';

import '../../../helpers/supabase_mocks.dart';

void main() {
  late CampaignRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
    repository = CampaignRepository(mockSupabase);
  });

  Map<String, dynamic> campaignJson({
    String id = 'campaign-1',
    bool isBoosted = false,
    String? boostEnd,
  }) {
    return {
      'id': id,
      'provider_id': 'provider-1',
      'title': 'Yaz Bakımı',
      'description': 'Kombi bakım kampanyası',
      'discount_rate': 20.0,
      'category_id': 'category-1',
      'city': 'İstanbul',
      'districts': ['Kadıköy', 'Ataşehir'],
      'image_url': null,
      'terms': null,
      'start_date': '2026-07-01',
      'end_date': '2026-07-31',
      'status': 'active',
      'is_boosted': isBoosted,
      'boost_start': isBoosted ? '2026-07-01T12:00:00Z' : null,
      'boost_end': boostEnd,
      'created_at': '2026-07-01T12:00:00Z',
      'updated_at': '2026-07-01T12:00:00Z',
    };
  }

  group('getActiveCampaigns', () {
    test('uses overlap filter for campaign districts', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([campaignJson()], state);
      when(
        () => mockSupabase.from('campaigns'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final campaigns = await repository.getActiveCampaigns(
        districts: ['Kadıköy'],
      );

      expect(campaigns.single.id, 'campaign-1');
      expect(state.overlapsColumn, 'districts');
      expect(state.overlapsValue, ['Kadıköy']);
    });

    test('boostedOnly requires an active boost end date', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([
        campaignJson(isBoosted: true, boostEnd: '2026-07-31T12:00:00Z'),
      ], state);
      when(
        () => mockSupabase.from('campaigns'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      await repository.getActiveCampaigns(boostedOnly: true);

      expect(state.eqFilters['is_boosted'], true);
      expect(state.gtColumn, 'boost_end');
      expect(state.gtValue, isA<String>());
    });
  });

  group('getProviderCampaigns', () {
    test('does not expose expired boost as active', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([
        campaignJson(isBoosted: true, boostEnd: '2020-01-01T12:00:00Z'),
      ], state);
      when(
        () => mockSupabase.from('campaigns'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final campaigns = await repository.getProviderCampaigns('provider-1');

      expect(campaigns.single.isBoosted, isFalse);
    });
  });
}
