import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/srv_transaction_status.dart';

void main() {
  group('SrvTransactionStatus', () {
    test('has 5 statuses', () {
      expect(SrvTransactionStatus.values.length, 5);
    });

    test('value returns correct string', () {
      expect(SrvTransactionStatus.approved.value, 'approved');
      expect(SrvTransactionStatus.pending.value, 'pending');
      expect(SrvTransactionStatus.underReview.value, 'under_review');
      expect(SrvTransactionStatus.cancelled.value, 'cancelled');
      expect(SrvTransactionStatus.refunded.value, 'refunded');
    });

    test('label returns Turkish label for each status', () {
      expect(SrvTransactionStatus.approved.label, 'Onaylandi');
      expect(SrvTransactionStatus.pending.label, 'Bekliyor');
      expect(SrvTransactionStatus.underReview.label, 'Incelemede');
      expect(SrvTransactionStatus.cancelled.label, 'Iptal Edildi');
      expect(SrvTransactionStatus.refunded.label, 'Iade Edildi');
    });

    test('all statuses have non-empty value and label', () {
      for (final status in SrvTransactionStatus.values) {
        expect(status.value, isNotEmpty);
        expect(status.label, isNotEmpty);
      }
    });
  });
}
