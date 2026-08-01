import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/provider_portfolio/domain/portfolio_item.dart';

void main() {
  group('PortfolioItem', () {
    final fullJson = {
      'id': 'pi-1',
      'provider_id': 'prov-1',
      'image_url': 'https://example.com/image.jpg',
      'title': 'Kitchen renovation',
      'description': 'Complete kitchen renovation project',
      'sort_order': 3,
      'created_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full portfolio item', () {
      final item = PortfolioItem.fromJson(fullJson);

      expect(item.id, 'pi-1');
      expect(item.providerId, 'prov-1');
      expect(item.imageUrl, 'https://example.com/image.jpg');
      expect(item.title, 'Kitchen renovation');
      expect(item.description, 'Complete kitchen renovation project');
      expect(item.sortOrder, 3);
      expect(item.createdAt, DateTime.utc(2026, 6, 10, 12));
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'pi-2',
        'provider_id': 'prov-2',
        'image_url': 'https://example.com/image2.jpg',
      };

      final item = PortfolioItem.fromJson(minimalJson);

      expect(item.title, isNull);
      expect(item.description, isNull);
      expect(item.sortOrder, 0); // default
      expect(item.createdAt, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final item = PortfolioItem.fromJson(fullJson);

      expect(item.providerId, 'prov-1');
      expect(item.imageUrl, 'https://example.com/image.jpg');
      expect(item.sortOrder, 3);
      expect(item.createdAt, isNotNull);
    });

    test('toJson includes all fields', () {
      final item = PortfolioItem(
        id: 'pi-1',
        providerId: 'prov-1',
        imageUrl: 'https://example.com/image.jpg',
      );

      final json = item.toJson();

      expect(json['id'], 'pi-1');
      expect(json['provider_id'], 'prov-1');
      expect(json['image_url'], 'https://example.com/image.jpg');
      expect(json['sort_order'], 0);
    });
  });
}
