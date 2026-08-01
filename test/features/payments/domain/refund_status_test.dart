import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/payments/domain/refund_status.dart';

void main() {
  group('RefundStatus', () {
    test('has 4 statuses in correct order', () {
      expect(RefundStatus.values.length, 4);
      expect(RefundStatus.values, [
        RefundStatus.pending,
        RefundStatus.approved,
        RefundStatus.rejected,
        RefundStatus.processed,
      ]);
    });

    test('name returns correct string values', () {
      expect(RefundStatus.pending.name, 'pending');
      expect(RefundStatus.approved.name, 'approved');
      expect(RefundStatus.rejected.name, 'rejected');
      expect(RefundStatus.processed.name, 'processed');
    });
  });
}
