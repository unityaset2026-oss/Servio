import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/catalog/domain/provider_search_result.dart';

void main() {
  group('ProviderSearchResult', () {
    final fullJson = {
      'id': 'prov-1',
      'profile_id': 'profile-1',
      'title': 'Ali Usta Tesisat',
      'full_name': 'Ali Yılmaz',
      'phone': '5321234567',
      'avatar_url': 'https://example.com/avatar.jpg',
      'portfolio_image_url': 'https://example.com/portfolio.jpg',
      'category_name': 'Tesisat',
      'city': 'İstanbul',
      'district': 'Kadıköy',
      'latitude': 40.9903,
      'longitude': 29.0292,
      'avg_rating': 4.5,
      'total_reviews': 120,
      'total_jobs': 350,
      'is_available': true,
      'description': 'Profesyonel tesisat hizmeti',
      'is_boosted': true,
      'boost_end': '2026-07-01T00:00:00Z',
    };

    test('fromJson parses full result correctly', () {
      final result = ProviderSearchResult.fromJson(fullJson);

      expect(result.id, 'prov-1');
      expect(result.profileId, 'profile-1');
      expect(result.title, 'Ali Usta Tesisat');
      expect(result.fullName, 'Ali Yılmaz');
      expect(result.phone, '5321234567');
      expect(result.avatarUrl, 'https://example.com/avatar.jpg');
      expect(result.portfolioImageUrl, 'https://example.com/portfolio.jpg');
      expect(result.categoryName, 'Tesisat');
      expect(result.city, 'İstanbul');
      expect(result.district, 'Kadıköy');
      expect(result.latitude, 40.9903);
      expect(result.longitude, 29.0292);
      expect(result.avgRating, 4.5);
      expect(result.totalReviews, 120);
      expect(result.totalJobs, 350);
      expect(result.isAvailable, true);
      expect(result.description, 'Profesyonel tesisat hizmeti');
      expect(result.isBoosted, true);
      expect(result.boostEnd, DateTime.utc(2026, 7, 1));
    });

    test('fromJson has default isBoosted false', () {
      final json = {'id': 'prov-2'};

      final result = ProviderSearchResult.fromJson(json);
      expect(result.isBoosted, false);
    });

    test('fromJson has null optional fields', () {
      final json = {'id': 'prov-3', 'is_boosted': false};

      final result = ProviderSearchResult.fromJson(json);
      expect(result.profileId, isNull);
      expect(result.title, isNull);
      expect(result.fullName, isNull);
      expect(result.avgRating, isNull);
      expect(result.totalReviews, isNull);
      expect(result.city, isNull);
      expect(result.district, isNull);
      expect(result.avatarUrl, isNull);
      expect(result.boostEnd, isNull);
    });

    test('toJson serializes correctly', () {
      final result = ProviderSearchResult(
        id: 'prov-4',
        title: 'Test',
        city: 'Ankara',
        latitude: 39.9334,
        longitude: 32.8597,
        avgRating: 3.8,
        totalReviews: 50,
        isBoosted: true,
      );

      final json = result.toJson();
      expect(json['id'], 'prov-4');
      expect(json['title'], 'Test');
      expect(json['city'], 'Ankara');
      expect(json['latitude'], 39.9334);
      expect(json['longitude'], 32.8597);
      expect(json['avg_rating'], 3.8);
      expect(json['total_reviews'], 50);
      expect(json['is_boosted'], true);
    });

    test('copyWith updates fields correctly', () {
      final original = ProviderSearchResult(id: 'prov-5', title: 'Original');

      final updated = original.copyWith(
        title: 'Updated',
        city: 'İzmir',
        avgRating: 4.0,
        isBoosted: true,
      );

      expect(updated.title, 'Updated');
      expect(updated.city, 'İzmir');
      expect(updated.avgRating, 4.0);
      expect(updated.isBoosted, true);
      expect(updated.id, 'prov-5');
    });
  });
}
