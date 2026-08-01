import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/srv_points/data/srv_points_repository.dart';
import 'package:servio/features/srv_points/domain/srv_transaction_filter.dart';
import 'package:servio/features/srv_points/domain/srv_transaction_type.dart';
import '../../../helpers/supabase_mocks.dart';

void main() {
  late SrvPointsRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
    repository = SrvPointsRepository(mockSupabase);
  });

  final tWalletMap = {
    'id': 'wallet-1',
    'profile_id': 'user-1',
    'provider_id': null,
    'role': 'customer',
    'total_points': 500,
    'available_points': 400,
    'pending_points': 50,
    'spent_points': 30,
    'frozen_points': 20,
    'updated_at': '2026-06-10T12:00:00Z',
  };

  final tProviderWalletMap = {
    'id': 'wallet-2',
    'profile_id': 'user-2',
    'provider_id': 'provider-1',
    'role': 'provider',
    'total_points': 1000,
    'available_points': 800,
    'pending_points': 100,
    'spent_points': 50,
    'frozen_points': 50,
    'updated_at': '2026-06-10T12:00:00Z',
  };

  final tTxMap = {
    'id': 'tx-1',
    'job_id': null,
    'appointment_id': null,
    'offer_id': null,
    'from_profile_id': 'user-1',
    'to_profile_id': null,
    'from_provider_id': null,
    'to_provider_id': null,
    'transaction_type': 'service_reward',
    'points_amount': 100,
    'status': 'approved',
    'risk_flag': false,
    'risk_reason': null,
    'admin_note': null,
    'created_by': 'system',
    'created_at': '2026-06-10T12:00:00Z',
    'confirmed_at': null,
  };

  final tRpcResponse = {'success': true, 'message': 'ok'};

  group('getCustomerWallet', () {
    test('profil idsine göre müşteri cüzdanını döndürür', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tWalletMap], state);
      when(() => mockSupabase.from('srv_points_wallets'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final wallet = await repository.getCustomerWallet('user-1');

      expect(wallet, isNotNull);
      expect(wallet!.id, 'wallet-1');
      expect(wallet.role, 'customer');
      expect(wallet.totalPoints, 500);
      expect(state.eqFilters['profile_id'], 'user-1');
      expect(state.eqFilters['role'], 'customer');
    });

    test('cüzdan bulunamazsa null döndürür', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([], state);
      when(() => mockSupabase.from('srv_points_wallets'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final wallet = await repository.getCustomerWallet('nonexistent');

      expect(wallet, isNull);
    });
  });

  group('getProviderWallet', () {
    test('provider idsine göre hizmet veren cüzdanını döndürür', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tProviderWalletMap], state);
      when(() => mockSupabase.from('srv_points_wallets'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final wallet = await repository.getProviderWallet('provider-1');

      expect(wallet, isNotNull);
      expect(wallet!.id, 'wallet-2');
      expect(wallet.role, 'provider');
      expect(wallet.providerId, 'provider-1');
      expect(wallet.totalPoints, 1000);
      expect(state.eqFilters['provider_id'], 'provider-1');
      expect(state.eqFilters['role'], 'provider');
    });
  });

  group('getTransactionsForProfile', () {
    test('type filter olmadan tüm işlemleri döndürür', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tTxMap], state);
      when(() => mockSupabase.from('srv_points_transactions'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final transactions =
          await repository.getTransactionsForProfile('user-1');

      expect(transactions.length, 1);
      expect(transactions.first.id, 'tx-1');
      expect(transactions.first.pointsAmount, 100);
      expect(transactions.first.transactionType,
          SrvTransactionType.serviceReward);
      expect(state.orderBy, 'created_at');
      expect(state.orderAscending, isFalse);
    });

    test('filter ile filtrelenmiş işlemleri döndürür', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tTxMap], state);
      when(() => mockSupabase.from('srv_points_transactions'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final transactions = await repository.getTransactionsForProfile(
        'user-1',
        filter: SrvTransactionFilter.earned,
      );

      expect(transactions.length, 1);
      expect(state.calls.contains('inFilter'), isTrue);
    });

    test('boş profil için boş liste döndürür', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([], state);
      when(() => mockSupabase.from('srv_points_transactions'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final transactions =
          await repository.getTransactionsForProfile('user-none');

      expect(transactions, isEmpty);
    });
  });

  group('confirmServiceCompletion', () {
    test('RPC ile hizmet tamamlamayı onaylar', () async {
      when(() => mockSupabase.rpc(
            'confirm_service_completion',
            params: any(named: 'params'),
          )).thenAnswer((_) => FakeRpcBuilder(tRpcResponse));

      final result = await repository.confirmServiceCompletion(
        jobId: 'job-1',
        appointmentId: 'appt-1',
        satisfaction: 'satisfied',
      );

      expect(result['success'], isTrue);
      verify(() => mockSupabase.rpc(
            'confirm_service_completion',
            params: {
              'p_job_id': 'job-1',
              'p_appointment_id': 'appt-1',
              'p_satisfaction': 'satisfied',
            },
          )).called(1);
    });
  });

  group('requestSrvDiscount', () {
    test('RPC ile SRV indirimi talep eder', () async {
      when(() => mockSupabase.rpc(
            'request_srv_discount',
            params: any(named: 'params'),
          )).thenAnswer((_) => FakeRpcBuilder(tRpcResponse));

      final result = await repository.requestSrvDiscount(
        offerId: 'offer-1',
        pointsAmount: 40,
      );

      expect(result['success'], isTrue);
      verify(() => mockSupabase.rpc(
            'request_srv_discount',
            params: {
              'p_offer_id': 'offer-1',
              'p_points_amount': 40,
            },
          )).called(1);
    });

    test('varsayılan 40 puan ile indirim talep eder', () async {
      when(() => mockSupabase.rpc(
            'request_srv_discount',
            params: any(named: 'params'),
          )).thenAnswer((_) => FakeRpcBuilder(tRpcResponse));

      final result = await repository.requestSrvDiscount(offerId: 'offer-2');

      expect(result['success'], isTrue);
      verify(() => mockSupabase.rpc(
            'request_srv_discount',
            params: {
              'p_offer_id': 'offer-2',
              'p_points_amount': 40,
            },
          )).called(1);
    });
  });

  group('getOrCreateCustomerWallet', () {
    test('mevcut cüzdan varsa onu döndürür', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tWalletMap], state);
      when(() => mockSupabase.from('srv_points_wallets'))
          .thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final wallet = await repository.getOrCreateCustomerWallet('user-1');

      expect(wallet.id, 'wallet-1');
    });
  });
}
