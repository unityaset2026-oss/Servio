import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/offers/domain/offer_provider_info.dart';

void main() {
  group('OfferProviderInfo', () {
    final fullJson = {
      'provider_id': 'prov-1',
      'provider_title': 'Ali Usta Tesisat',
      'provider_full_name': 'Ali Yılmaz',
      'provider_avg_rating': 4.8,
      'provider_total_reviews': 95,
      'provider_city': 'İstanbul',
      'provider_district': 'Kadıköy',
      'provider_avatar_url': 'https://example.com/avatar.jpg',
      'provider_phone': '5321234567',
    };

    test('fromJson parses full info correctly', () {
      final info = OfferProviderInfo.fromJson(fullJson);

      expect(info.providerId, 'prov-1');
      expect(info.title, 'Ali Usta Tesisat');
      expect(info.fullName, 'Ali Yılmaz');
      expect(info.avgRating, 4.8);
      expect(info.totalReviews, 95);
      expect(info.city, 'İstanbul');
      expect(info.district, 'Kadıköy');
      expect(info.avatarUrl, 'https://example.com/avatar.jpg');
      expect(info.phone, '5321234567');
    });

    test('fromJson handles missing title gracefully', () {
      final json = {'provider_id': 'prov-2'};

      final info = OfferProviderInfo.fromJson(json);
      expect(info.providerId, 'prov-2');
      expect(info.title, '');
    });

    test('fromJson has null optional fields', () {
      final json = {'provider_id': 'prov-3', 'provider_title': 'Test'};

      final info = OfferProviderInfo.fromJson(json);
      expect(info.fullName, isNull);
      expect(info.avgRating, isNull);
      expect(info.totalReviews, isNull);
      expect(info.city, isNull);
      expect(info.district, isNull);
      expect(info.avatarUrl, isNull);
      expect(info.phone, isNull);
    });

    test('fromJson handles num types correctly', () {
      final json = {
        'provider_id': 'prov-4',
        'provider_title': 'Test',
        'provider_avg_rating': 4,
        'provider_total_reviews': 10,
      };

      final info = OfferProviderInfo.fromJson(json);
      expect(info.avgRating, 4.0);
      expect(info.totalReviews, 10);
    });

    test('constructor creates with required fields', () {
      const info = OfferProviderInfo(providerId: 'prov-5', title: 'Test Usta');

      expect(info.providerId, 'prov-5');
      expect(info.title, 'Test Usta');
      expect(info.fullName, isNull);
    });

    test('constructor creates with all fields', () {
      const info = OfferProviderInfo(
        providerId: 'prov-6',
        title: 'Usta',
        fullName: 'Mehmet Demir',
        avgRating: 4.2,
        totalReviews: 30,
        city: 'Ankara',
        district: 'Çankaya',
        avatarUrl: 'https://example.com/a.jpg',
        phone: '5551234567',
      );

      expect(info.providerId, 'prov-6');
      expect(info.fullName, 'Mehmet Demir');
      expect(info.avgRating, 4.2);
      expect(info.totalReviews, 30);
      expect(info.city, 'Ankara');
      expect(info.district, 'Çankaya');
      expect(info.avatarUrl, 'https://example.com/a.jpg');
      expect(info.phone, '5551234567');
    });
  });
}
