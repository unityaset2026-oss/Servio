import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/provider_promotion.dart';
import 'package:servio/features/srv_points/domain/provider_promotion_status.dart';

void main() {
  group('ProviderPromotion', () {
    final fullPromotionJson = {
      'id': 'promo-123',
      'provider_id': 'provider-1',
      'promotion_type': 'featured',
      'campaign_id': 'camp-1',
      'points_spent': 100,
      'start_time': '2026-07-01T00:00:00Z',
      'end_time': '2026-07-07T23:59:59Z',
      'status': 'active',
      'created_at': '2026-06-30T12:00:00Z',
    };

    test('ProviderPromotion.fromJson tüm alanları doğru ayrıştırır', () {
      final promo = ProviderPromotion.fromJson(fullPromotionJson);

      expect(promo.id, 'promo-123');
      expect(promo.providerId, 'provider-1');
      expect(promo.promotionType, 'featured');
      expect(promo.campaignId, 'camp-1');
      expect(promo.pointsSpent, 100);
      expect(promo.startTime, DateTime.utc(2026, 7, 1));
      expect(promo.endTime, DateTime.utc(2026, 7, 7, 23, 59, 59));
      expect(promo.status, ProviderPromotionStatus.active);
      expect(promo.createdAt, DateTime.utc(2026, 6, 30, 12, 0, 0));
    });

    test('ProviderPromotion.toJson snake_case ile serileştirir', () {
      final promo = ProviderPromotion(
        id: 'promo-1',
        providerId: 'p-1',
        promotionType: 'featured',
        pointsSpent: 50,
        startTime: DateTime(2026, 7, 1),
        endTime: DateTime(2026, 7, 7),
      );

      final json = promo.toJson();

      expect(json['id'], 'promo-1');
      expect(json['provider_id'], 'p-1');
      expect(json['promotion_type'], 'featured');
      expect(json['points_spent'], 50);
      expect(json['start_time'], '2026-07-01T00:00:00.000');
      expect(json['status'], 'active');
    });

    test('ProviderPromotion varsayılan status active', () {
      final promo = ProviderPromotion(
        id: 'promo-1',
        providerId: 'p-1',
        promotionType: 'featured',
        pointsSpent: 50,
        startTime: DateTime(2026, 7, 1),
        endTime: DateTime(2026, 7, 7),
      );

      expect(promo.status, ProviderPromotionStatus.active);
    });

    test('ProviderPromotion.fromJson isteğe bağlı alanlar null olabilir', () {
      final json = {
        'id': 'promo-1',
        'provider_id': 'p-1',
        'promotion_type': 'featured',
        'points_spent': 50,
        'start_time': '2026-07-01T00:00:00Z',
        'end_time': '2026-07-07T00:00:00Z',
      };

      final promo = ProviderPromotion.fromJson(json);

      expect(promo.campaignId, isNull);
      expect(promo.createdAt, isNull);
      expect(promo.status, ProviderPromotionStatus.active);
    });

    test('ProviderPromotion.fromJson farklı statüleri ayrıştırır', () {
      final statuses = {
        'active': ProviderPromotionStatus.active,
        'expired': ProviderPromotionStatus.expired,
        'cancelled': ProviderPromotionStatus.cancelled,
        'under_review': ProviderPromotionStatus.underReview,
      };

      for (final entry in statuses.entries) {
        final json = {
          'id': 'promo-1',
          'provider_id': 'p-1',
          'promotion_type': 'featured',
          'points_spent': 50,
          'start_time': '2026-07-01T00:00:00Z',
          'end_time': '2026-07-07T00:00:00Z',
          'status': entry.key,
        };
        final promo = ProviderPromotion.fromJson(json);
        expect(promo.status, entry.value,
            reason: 'Status eşleşmedi: ${entry.key}');
      }
    });

    test('ProviderPromotion copyWith ile alanlar güncellenebilir', () {
      final promo = ProviderPromotion(
        id: 'promo-1',
        providerId: 'p-1',
        promotionType: 'featured',
        pointsSpent: 50,
        startTime: DateTime(2026, 7, 1),
        endTime: DateTime(2026, 7, 7),
      );

      final updated = promo.copyWith(
        pointsSpent: 75,
        status: ProviderPromotionStatus.expired,
      );

      expect(updated.pointsSpent, 75);
      expect(updated.status, ProviderPromotionStatus.expired);
      expect(updated.promotionType, 'featured');
      expect(updated.id, 'promo-1');
    });
  });
}
