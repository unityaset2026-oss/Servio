import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/payments/domain/transaction_status.dart';

void main() {
  group('TransactionStatus', () {
    test('has 6 statuses in correct order', () {
      expect(TransactionStatus.values.length, 6);
      expect(TransactionStatus.values, [
        TransactionStatus.pending,
        TransactionStatus.paid,
        TransactionStatus.transferred,
        TransactionStatus.refunded,
        TransactionStatus.partiallyRefunded,
        TransactionStatus.failed,
      ]);
    });

    test('name returns correct string values', () {
      expect(TransactionStatus.pending.name, 'pending');
      expect(TransactionStatus.paid.name, 'paid');
      expect(TransactionStatus.transferred.name, 'transferred');
      expect(TransactionStatus.refunded.name, 'refunded');
      expect(TransactionStatus.partiallyRefunded.name, 'partiallyRefunded');
      expect(TransactionStatus.failed.name, 'failed');
    });
  });
}
