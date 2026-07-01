import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/provider_promotion_status.dart';

void main() {
  group('ProviderPromotionStatus', () {
    test('has 4 statuses in correct order', () {
      expect(ProviderPromotionStatus.values.length, 4);
      expect(ProviderPromotionStatus.values, [
        ProviderPromotionStatus.active,
        ProviderPromotionStatus.expired,
        ProviderPromotionStatus.cancelled,
        ProviderPromotionStatus.underReview,
      ]);
    });

    test('value returns correct string for default names', () {
      expect(ProviderPromotionStatus.active.value, 'active');
      expect(ProviderPromotionStatus.expired.value, 'expired');
      expect(ProviderPromotionStatus.cancelled.value, 'cancelled');
    });

    test('value returns snake_case for underReview', () {
      expect(ProviderPromotionStatus.underReview.value, 'under_review');
    });

    test('label returns Turkish label for each status', () {
      expect(ProviderPromotionStatus.active.label, 'Aktif');
      expect(ProviderPromotionStatus.expired.label, 'Suresi Doldu');
      expect(ProviderPromotionStatus.cancelled.label, 'Iptal Edildi');
      expect(ProviderPromotionStatus.underReview.label, 'Incelemede');
    });

    test('all statuses have non-empty label', () {
      for (final status in ProviderPromotionStatus.values) {
        expect(status.label, isNotEmpty);
      }
    });

    test('all statuses have non-empty value', () {
      for (final status in ProviderPromotionStatus.values) {
        expect(status.value, isNotEmpty);
      }
    });
  });
}
