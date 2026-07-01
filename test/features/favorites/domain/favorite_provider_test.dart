import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/favorites/domain/favorite_provider.dart';

void main() {
  group('FavoriteProvider', () {
    final fullJson = {
      'id': 'fav-1',
      'customer_id': 'cust-1',
      'provider_id': 'prov-1',
      'created_at': '2026-06-01T12:00:00Z',
    };

    test('fromJson parses full favorite correctly', () {
      final favorite = FavoriteProvider.fromJson(fullJson);

      expect(favorite.id, 'fav-1');
      expect(favorite.customerId, 'cust-1');
      expect(favorite.providerId, 'prov-1');
      expect(favorite.createdAt, DateTime.utc(2026, 6, 1, 12));
    });

    test('fromJson handles missing createdAt', () {
      final json = {
        'id': 'fav-2',
        'customer_id': 'cust-2',
        'provider_id': 'prov-2',
      };

      final favorite = FavoriteProvider.fromJson(json);
      expect(favorite.createdAt, isNull);
    });

    test('toJson serializes correctly', () {
      final favorite = FavoriteProvider(
        id: 'fav-3',
        customerId: 'cust-3',
        providerId: 'prov-3',
      );

      final json = favorite.toJson();
      expect(json['id'], 'fav-3');
      expect(json['customer_id'], 'cust-3');
      expect(json['provider_id'], 'prov-3');
    });

    test('copyWith updates fields correctly', () {
      final original = FavoriteProvider(
        id: 'fav-4',
        customerId: 'cust-4',
        providerId: 'prov-4',
      );

      final updated = original.copyWith(providerId: 'prov-5');

      expect(updated.providerId, 'prov-5');
      expect(updated.customerId, 'cust-4');
      expect(updated.id, 'fav-4');
    });
  });
}
