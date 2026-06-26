import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/campaign.dart';
import 'package:servio/features/srv_points/domain/campaign_status.dart';

void main() {
  group('Campaign', () {
    final fullCampaignJson = {
      'id': 'camp-123',
      'provider_id': 'provider-1',
      'title': 'Yaz İndirimi',
      'description': 'Tüm hizmetlerde %20 indirim',
      'discount_rate': 20.0,
      'category_id': 'cat-1',
      'city': 'İstanbul',
      'districts': ['Kadıköy', 'Beşiktaş'],
      'image_url': 'https://example.com/campaign.jpg',
      'terms': 'Geçerli şartlar...',
      'start_date': '2026-07-01T00:00:00Z',
      'end_date': '2026-07-31T23:59:59Z',
      'status': 'active',
      'is_boosted': true,
      'boost_start': '2026-07-01T00:00:00Z',
      'boost_end': '2026-07-07T23:59:59Z',
      'created_at': '2026-06-20T12:00:00Z',
      'updated_at': '2026-06-20T12:00:00Z',
    };

    test('Campaign.fromJson tüm alanları doğru ayrıştırır', () {
      final campaign = Campaign.fromJson(fullCampaignJson);

      expect(campaign.id, 'camp-123');
      expect(campaign.providerId, 'provider-1');
      expect(campaign.title, 'Yaz İndirimi');
      expect(campaign.description, 'Tüm hizmetlerde %20 indirim');
      expect(campaign.discountRate, 20.0);
      expect(campaign.categoryId, 'cat-1');
      expect(campaign.city, 'İstanbul');
      expect(campaign.districts, ['Kadıköy', 'Beşiktaş']);
      expect(campaign.imageUrl, 'https://example.com/campaign.jpg');
      expect(campaign.terms, 'Geçerli şartlar...');
      expect(campaign.startDate, DateTime.utc(2026, 7, 1));
      expect(campaign.endDate, DateTime.utc(2026, 7, 31, 23, 59, 59));
      expect(campaign.status, CampaignStatus.active);
      expect(campaign.isBoosted, isTrue);
      expect(campaign.boostStart, DateTime.utc(2026, 7, 1));
      expect(campaign.boostEnd, DateTime.utc(2026, 7, 7, 23, 59, 59));
    });

    test('Campaign.toJson snake_case ile serileştirir', () {
      final campaign = Campaign(
        id: 'camp-1',
        providerId: 'p-1',
        title: 'Test',
        discountRate: 10.0,
        startDate: DateTime(2026, 7, 1),
        endDate: DateTime(2026, 7, 31),
      );

      final json = campaign.toJson();

      expect(json['id'], 'camp-1');
      expect(json['provider_id'], 'p-1');
      expect(json['title'], 'Test');
      expect(json['discount_rate'], 10.0);
      expect(json['start_date'], '2026-07-01T00:00:00.000');
      expect(json['status'], 'draft');
    });

    test('Campaign varsayılan status draft', () {
      final campaign = Campaign(
        id: 'camp-1',
        providerId: 'p-1',
        title: 'Test',
        discountRate: 10.0,
        startDate: DateTime(2026, 7, 1),
        endDate: DateTime(2026, 7, 31),
      );

      expect(campaign.status, CampaignStatus.draft);
    });

    test('Campaign varsayılan is_boosted false', () {
      final campaign = Campaign(
        id: 'camp-1',
        providerId: 'p-1',
        title: 'Test',
        discountRate: 10.0,
        startDate: DateTime(2026, 7, 1),
        endDate: DateTime(2026, 7, 31),
      );

      expect(campaign.isBoosted, isFalse);
    });

    test('Campaign.fromJson isteğe bağlı alanlar null olabilir', () {
      final json = {
        'id': 'camp-1',
        'provider_id': 'p-1',
        'title': 'Test',
        'discount_rate': 10.0,
        'start_date': '2026-07-01T00:00:00Z',
        'end_date': '2026-07-31T00:00:00Z',
      };

      final campaign = Campaign.fromJson(json);

      expect(campaign.description, isNull);
      expect(campaign.categoryId, isNull);
      expect(campaign.city, isNull);
      expect(campaign.districts, isNull);
      expect(campaign.imageUrl, isNull);
      expect(campaign.terms, isNull);
      expect(campaign.boostStart, isNull);
      expect(campaign.boostEnd, isNull);
      expect(campaign.createdAt, isNull);
      expect(campaign.updatedAt, isNull);
      expect(campaign.isBoosted, isFalse);
      expect(campaign.status, CampaignStatus.draft);
    });

    test('Campaign copyWith ile alanlar güncellenebilir', () {
      final campaign = Campaign(
        id: 'camp-1',
        providerId: 'p-1',
        title: 'Test',
        discountRate: 10.0,
        startDate: DateTime(2026, 7, 1),
        endDate: DateTime(2026, 7, 31),
      );

      final updated = campaign.copyWith(
        title: 'Güncellendi',
        status: CampaignStatus.active,
        isBoosted: true,
      );

      expect(updated.title, 'Güncellendi');
      expect(updated.status, CampaignStatus.active);
      expect(updated.isBoosted, isTrue);
      expect(updated.discountRate, 10.0);
      expect(updated.providerId, 'p-1');
    });
  });
}
