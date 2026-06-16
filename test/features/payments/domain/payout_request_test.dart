import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/payments/domain/payout_request.dart';
import 'package:servio/features/payments/domain/payout_status.dart';

void main() {
  group('PayoutRequest', () {
    final fullJson = {
      'id': 'pr-1',
      'provider_id': 'prov-1',
      'transaction_id': 'tx-1',
      'amount': 425.0,
      'iban': 'TR330006100519786457841326',
      'status': 'processing',
      'iyzico_payout_id': 'iyzico-123',
      'completed_at': '2026-06-11T12:00:00Z',
      'created_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full payout request', () {
      final pr = PayoutRequest.fromJson(fullJson);

      expect(pr.id, 'pr-1');
      expect(pr.providerId, 'prov-1');
      expect(pr.transactionId, 'tx-1');
      expect(pr.amount, 425.0);
      expect(pr.iban, 'TR330006100519786457841326');
      expect(pr.status, PayoutStatus.processing);
      expect(pr.iyzicoPayoutId, 'iyzico-123');
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'pr-2',
        'provider_id': 'prov-2',
        'transaction_id': 'tx-2',
        'amount': 300.0,
        'iban': 'TR330006100519786457841327',
      };

      final pr = PayoutRequest.fromJson(minimalJson);

      expect(pr.status, PayoutStatus.pending);
      expect(pr.iyzicoPayoutId, isNull);
      expect(pr.completedAt, isNull);
      expect(pr.createdAt, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final pr = PayoutRequest.fromJson(fullJson);

      expect(pr.transactionId, 'tx-1');
      expect(pr.iyzicoPayoutId, 'iyzico-123');
      expect(pr.createdAt, isNotNull);
    });

    test('toJson uses status.value', () {
      final pr = PayoutRequest(
        id: 'pr-1',
        providerId: 'prov-1',
        transactionId: 'tx-1',
        amount: 425.0,
        iban: 'TR330006100519786457841326',
        status: PayoutStatus.completed,
      );

      final json = pr.toJson();

      expect(json['status'], 'completed');
    });
  });
}
