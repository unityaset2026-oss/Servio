import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/payments/domain/transaction.dart';
import 'package:servio/features/payments/domain/transaction_status.dart';

void main() {
  group('Transaction', () {
    final fullJson = {
      'id': 'tx-1',
      'job_id': 'job-1',
      'offer_id': 'offer-1',
      'customer_id': 'cust-1',
      'provider_id': 'prov-1',
      'amount': 500.0,
      'commission_rate': 15.0,
      'commission_amount': 75.0,
      'provider_amount': 425.0,
      'payment_id': 'pay-1',
      'payment_transaction_id': 'ptx-1',
      'sub_merchant_key': 'sub-1',
      'sub_merchant_price': 100.0,
      'sub_merchant_payout_rate': 85.0,
      'sub_merchant_payout_amount': 85.0,
      'payment_status': 'paid',
      'paid_at': '2026-06-10T12:00:00Z',
      'transferred_at': '2026-06-11T12:00:00Z',
      'refunded_at': null,
      'created_at': '2026-06-09T12:00:00Z',
      'updated_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full transaction', () {
      final tx = Transaction.fromJson(fullJson);

      expect(tx.id, 'tx-1');
      expect(tx.jobId, 'job-1');
      expect(tx.amount, 500.0);
      expect(tx.commissionRate, 15.0);
      expect(tx.paymentStatus, TransactionStatus.paid);
      expect(tx.paidAt, DateTime.utc(2026, 6, 10, 12));
      expect(tx.subMerchantPayoutRate, 85.0);
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'tx-2',
        'job_id': 'job-2',
        'offer_id': 'offer-2',
        'customer_id': 'cust-2',
        'provider_id': 'prov-2',
        'amount': 300.0,
        'commission_rate': 15.0,
        'commission_amount': 45.0,
        'provider_amount': 255.0,
      };

      final tx = Transaction.fromJson(minimalJson);

      expect(tx.paymentId, isNull);
      expect(tx.paymentTransactionId, isNull);
      expect(tx.subMerchantKey, isNull);
      expect(tx.paymentStatus, TransactionStatus.pending);
    });

    test('fromJson maps snake_case keys', () {
      final tx = Transaction.fromJson(fullJson);

      expect(tx.customerId, 'cust-1');
      expect(tx.providerId, 'prov-1');
      expect(tx.subMerchantKey, 'sub-1');
      expect(tx.createdAt, isNotNull);
    });

    test('toJson includes all required fields', () {
      final tx = Transaction(
        id: 'tx-1',
        jobId: 'job-1',
        offerId: 'offer-1',
        customerId: 'cust-1',
        providerId: 'prov-1',
        amount: 500.0,
        commissionAmount: 75.0,
        providerAmount: 425.0,
      );

      final json = tx.toJson();

      expect(json['id'], 'tx-1');
      expect(json['amount'], 500.0);
      expect(json['payment_status'], 'pending');
    });

    test('toJson uses status.value for paymentStatus', () {
      final tx = Transaction(
        id: 'tx-1',
        jobId: 'job-1',
        offerId: 'offer-1',
        customerId: 'cust-1',
        providerId: 'prov-1',
        amount: 500.0,
        commissionAmount: 75.0,
        providerAmount: 425.0,
        paymentStatus: TransactionStatus.partiallyRefunded,
      );

      final json = tx.toJson();

      expect(json['payment_status'], 'partially_refunded');
    });
  });
}
