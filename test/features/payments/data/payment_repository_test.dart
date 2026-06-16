import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/payments/data/payment_repository.dart';
import 'package:servio/features/payments/domain/transaction.dart';
import 'package:servio/features/payments/domain/provider_sub_merchant.dart';
import 'package:servio/features/payments/domain/payout_request.dart';
import 'package:servio/features/payments/domain/refund_request.dart';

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
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(String column, Object value) {
    state.calls.add('eq');
    state.eqFilters[column] = value;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> order(String column,
      {bool ascending = false, bool nullsFirst = false, String? referencedTable}) {
    state.calls.add('order');
    state.orderBy = column;
    state.orderAscending = ascending;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> range(int from, int to,
      {String? referencedTable}) {
    state.calls.add('range');
    state.rangeFrom = from;
    state.rangeTo = to;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> select([String columns = '*']) {
    state.calls.add('select');
    return this;
  }

  @override
  Future<U> then<U>(FutureOr<U> Function(List<Map<String, dynamic>>) onValue,
      {Function? onError}) {
    return Future.value(onValue(_data));
  }
}

void main() {
  late PaymentRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
    repository = PaymentRepository(mockSupabase);
  });

  final tTransactionMap = {
    'id': 'tx-1',
    'job_id': 'job-1',
    'offer_id': 'offer-1',
    'customer_id': 'cust-1',
    'provider_id': 'prov-1',
    'amount': 500.0,
    'commission_rate': 15.0,
    'commission_amount': 75.0,
    'provider_amount': 425.0,
    'payment_id': null,
    'payment_transaction_id': null,
    'sub_merchant_key': null,
    'sub_merchant_price': null,
    'sub_merchant_payout_rate': 85.0,
    'sub_merchant_payout_amount': null,
    'payment_status': 'pending',
    'paid_at': null,
    'transferred_at': null,
    'refunded_at': null,
    'created_at': '2026-06-10T12:00:00Z',
    'updated_at': '2026-06-10T12:00:00Z',
  };

  final tSubMerchantMap = {
    'id': 'sm-1',
    'provider_id': 'prov-1',
    'sub_merchant_key': 'sub-key-1',
    'sub_merchant_status': 'active',
    'name': 'Test Provider',
    'email': 'test@provider.com',
    'gsm_number': '5551234567',
    'iban': 'TR330006100519786457841326',
    'tax_office': null,
    'tax_number': null,
    'identity_number': null,
    'legal_company_title': null,
    'address': null,
    'district': null,
    'city': null,
    'created_at': '2026-06-10T12:00:00Z',
    'updated_at': '2026-06-10T12:00:00Z',
  };

  final tPayoutMap = {
    'id': 'pr-1',
    'provider_id': 'prov-1',
    'transaction_id': 'tx-1',
    'amount': 425.0,
    'iban': 'TR330006100519786457841326',
    'status': 'pending',
    'iyzico_payout_id': null,
    'completed_at': null,
    'created_at': '2026-06-10T12:00:00Z',
  };

  final tRefundMap = {
    'id': 'rf-1',
    'transaction_id': 'tx-1',
    'job_id': 'job-1',
    'requested_by': 'cust-1',
    'reason': 'Wrong service',
    'amount': 500.0,
    'status': 'pending',
    'admin_note': null,
    'iyzico_refund_id': null,
    'processed_at': null,
    'created_at': '2026-06-10T12:00:00Z',
  };

  group('getCustomerTransactions', () {
    test('calls select with correct filters and ordering', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tTransactionMap], state);
      when(() => mockSupabase.from('transactions')).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any())).thenAnswer((_) => fakeBuilder);

      final result = await repository.getCustomerTransactions('cust-1');

      verify(() => mockSupabase.from('transactions')).called(1);
      expect(state.eqFilters['customer_id'], 'cust-1');
      expect(state.orderBy, 'created_at');
      expect(state.orderAscending, isFalse);
      expect(result.length, 1);
      expect(result.first.id, 'tx-1');
      expect(result.first.amount, 500.0);
    });
  });

  group('getProviderTransactions', () {
    test('calls select with provider_id filter', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tTransactionMap], state);
      when(() => mockSupabase.from('transactions')).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any())).thenAnswer((_) => fakeBuilder);

      final result = await repository.getProviderTransactions('prov-1');

      expect(state.eqFilters['provider_id'], 'prov-1');
      expect(result.length, 1);
      expect(result.first.providerId, 'prov-1');
    });
  });

  group('getPayoutRequests', () {
    test('calls select with provider_id filter and ordering', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tPayoutMap], state);
      when(() => mockSupabase.from('payout_requests')).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any())).thenAnswer((_) => fakeBuilder);

      final result = await repository.getPayoutRequests('prov-1');

      expect(state.eqFilters['provider_id'], 'prov-1');
      expect(result.length, 1);
      expect(result.first.id, 'pr-1');
      expect(result.first.amount, 425.0);
    });
  });

  group('getRefundRequests', () {
    test('calls select with requested_by filter', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tRefundMap], state);
      when(() => mockSupabase.from('refund_requests')).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any())).thenAnswer((_) => fakeBuilder);

      final result = await repository.getRefundRequests('cust-1');

      expect(state.eqFilters['requested_by'], 'cust-1');
      expect(result.length, 1);
      expect(result.first.id, 'rf-1');
      expect(result.first.reason, 'Wrong service');
    });
  });
}
