import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/services/supabase_provider.dart';
import 'package:servio/features/srv_points/data/campaign_repository.dart';
import 'package:servio/features/srv_points/data/promotion_repository.dart';
import 'package:servio/features/srv_points/data/srv_points_repository.dart';
import 'package:servio/features/srv_points/presentation/controllers/srv_providers.dart';

import '../../../../helpers/supabase_mocks.dart';

void main() {
  late ProviderContainer container;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();

    container = ProviderContainer(
      overrides: [
        supabaseClientProvider.overrideWithValue(mockSupabase),
        srvPointsRepositoryProvider.overrideWith(
          (ref) => SrvPointsRepository(mockSupabase),
        ),
        campaignRepositoryProvider.overrideWith(
          (ref) => CampaignRepository(mockSupabase),
        ),
        promotionRepositoryProvider.overrideWith(
          (ref) => PromotionRepository(mockSupabase),
        ),
      ],
    );
  });

  tearDown(() {
    container.dispose();
    resetMocktailState();
  });

  group('currentProviderIdProvider', () {
    test('auth user yoksa null döndürür', () async {
      final result = container.read(currentProviderIdProvider);
      expect(result.valueOrNull, isNull);
    });
  });

  group('providerWalletProvider', () {
    test('currentProviderIdProvider null ise null döndürür', () {
      final asyncValue = container.read(providerWalletProvider);
      expect(asyncValue.valueOrNull, isNull);
    });
  });

  group('customerWalletProvider', () {
    test('auth user yoksa null döndürür', () {
      final asyncValue = container.read(customerWalletProvider);
      expect(asyncValue.valueOrNull, isNull);
    });
  });

  group('providerCampaignsProvider', () {
    test('provider bulunamazsa boş liste döndürür', () {
      final asyncValue = container.read(providerCampaignsProvider);
      expect(asyncValue.valueOrNull, isEmpty);
    });
  });

  group('activePromotionProvider', () {
    test('provider bulunamazsa null döndürür', () {
      final asyncValue = container.read(activePromotionProvider);
      expect(asyncValue.valueOrNull, isNull);
    });
  });

  group('promotionHistoryProvider', () {
    test('provider bulunamazsa boş liste döndürür', () {
      final asyncValue = container.read(promotionHistoryProvider);
      expect(asyncValue.valueOrNull, isEmpty);
    });
  });

  group('repository mock chains', () {
    test('SrvPointsRepository calls through mock chain correctly', () async {
      final repo = SrvPointsRepository(mockSupabase);
      final state = FakePostgrestBuilder([], BuilderState());

      when(() => mockSupabase.from('srv_points_wallets'))
          .thenAnswer((_) => mockQueryBuilder);
      when(() => mockQueryBuilder.select(any()))
          .thenAnswer((_) => state);

      final result = await repo.getCustomerWallet('test-user');
      expect(result, isNull);
      verify(() => mockSupabase.from('srv_points_wallets')).called(1);
    });

    test('PromotionRepository calls through mock chain correctly', () async {
      final repo = PromotionRepository(mockSupabase);
      final state = FakePostgrestBuilder([], BuilderState());

      when(() => mockSupabase.from('provider_promotions'))
          .thenAnswer((_) => mockQueryBuilder);
      when(() => mockQueryBuilder.select(any()))
          .thenAnswer((_) => state);

      final result = await repo.getActivePromotion('prov-1');
      expect(result, isNull);
      verify(() => mockSupabase.from('provider_promotions')).called(1);
    });
  });
}
