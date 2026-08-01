import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/provider_portfolio/domain/portfolio_collection.dart';

void main() {
  group('PortfolioCollection', () {
    final fullJson = {
      'id': 'col-1',
      'provider_id': 'prov-1',
      'title': 'Tesisat İşleri',
      'description': 'Su tesisatı onarım örnekleri',
      'sort_order': 2,
      'created_at': '2026-06-01T12:00:00Z',
    };

    test('fromJson parses full collection correctly', () {
      final collection = PortfolioCollection.fromJson(fullJson);

      expect(collection.id, 'col-1');
      expect(collection.providerId, 'prov-1');
      expect(collection.title, 'Tesisat İşleri');
      expect(collection.description, 'Su tesisatı onarım örnekleri');
      expect(collection.sortOrder, 2);
      expect(collection.createdAt, DateTime.utc(2026, 6, 1, 12));
    });

    test('fromJson has default sortOrder 0', () {
      final json = {
        'id': 'col-2',
        'provider_id': 'prov-2',
        'title': 'Elektrik',
      };

      final collection = PortfolioCollection.fromJson(json);

      expect(collection.sortOrder, 0);
      expect(collection.description, isNull);
      expect(collection.createdAt, isNull);
    });

    test('toJson serializes correctly', () {
      final collection = PortfolioCollection(
        id: 'col-3',
        providerId: 'prov-3',
        title: 'Boya İşleri',
        sortOrder: 1,
        createdAt: DateTime(2026, 6, 1),
      );

      final json = collection.toJson();

      expect(json['id'], 'col-3');
      expect(json['provider_id'], 'prov-3');
      expect(json['title'], 'Boya İşleri');
      expect(json['sort_order'], 1);
      expect(json['created_at'], isNotEmpty);
    });

    test('copyWith updates fields correctly', () {
      final original = PortfolioCollection(
        id: 'col-4',
        providerId: 'prov-4',
        title: 'Test',
      );

      final updated = original.copyWith(
        title: 'Yeni Başlık',
        sortOrder: 5,
        description: 'Yeni açıklama',
      );

      expect(updated.title, 'Yeni Başlık');
      expect(updated.sortOrder, 5);
      expect(updated.description, 'Yeni açıklama');
      expect(updated.id, 'col-4');
      expect(updated.providerId, 'prov-4');
    });
  });
}
