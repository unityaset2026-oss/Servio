import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/payments/domain/payout_status.dart';

void main() {
  group('PayoutStatus', () {
    test('has 4 statuses in correct order', () {
      expect(PayoutStatus.values.length, 4);
      expect(PayoutStatus.values, [
        PayoutStatus.pending,
        PayoutStatus.processing,
        PayoutStatus.completed,
        PayoutStatus.failed,
      ]);
    });

    test('name returns correct string values', () {
      expect(PayoutStatus.pending.name, 'pending');
      expect(PayoutStatus.processing.name, 'processing');
      expect(PayoutStatus.completed.name, 'completed');
      expect(PayoutStatus.failed.name, 'failed');
    });
  });
}
