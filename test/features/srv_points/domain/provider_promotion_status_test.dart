import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/provider_promotion_status.dart';
import 'package:servio/l10n/generated/app_localizations_tr.dart';

void main() {
  final l10n = AppLocalizationsTr();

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
      expect(ProviderPromotionStatus.active.label(l10n), l10n.promotionActive);
      expect(
        ProviderPromotionStatus.expired.label(l10n),
        l10n.promotionExpired,
      );
      expect(
        ProviderPromotionStatus.cancelled.label(l10n),
        l10n.promotionCancelled,
      );
      expect(
        ProviderPromotionStatus.underReview.label(l10n),
        l10n.promotionUnderReview,
      );
    });

    test('all statuses have non-empty label', () {
      for (final status in ProviderPromotionStatus.values) {
        expect(status.label(l10n), isNotEmpty);
      }
    });

    test('all statuses have non-empty value', () {
      for (final status in ProviderPromotionStatus.values) {
        expect(status.value, isNotEmpty);
      }
    });
  });
}
