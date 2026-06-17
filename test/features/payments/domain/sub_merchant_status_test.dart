import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/payments/domain/sub_merchant_status.dart';

void main() {
  group('SubMerchantStatus', () {
    test('has 4 statuses in correct order', () {
      expect(SubMerchantStatus.values.length, 4);
      expect(SubMerchantStatus.values, [
        SubMerchantStatus.pending,
        SubMerchantStatus.active,
        SubMerchantStatus.suspended,
        SubMerchantStatus.rejected,
      ]);
    });

    test('name returns correct string values', () {
      expect(SubMerchantStatus.pending.name, 'pending');
      expect(SubMerchantStatus.active.name, 'active');
      expect(SubMerchantStatus.suspended.name, 'suspended');
      expect(SubMerchantStatus.rejected.name, 'rejected');
    });
  });
}
