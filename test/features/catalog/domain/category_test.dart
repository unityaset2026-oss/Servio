import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/catalog/domain/category.dart';

void main() {
  group('Category', () {
    final fullJson = {
      'id': 'cat-1',
      'name': 'Elektrik',
      'slug': 'elektrik',
      'icon': 'electric',
      'parent_id': 'parent-1',
      'sort_order': 5,
      'is_active': true,
      'created_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full category', () {
      final cat = Category.fromJson(fullJson);

      expect(cat.id, 'cat-1');
      expect(cat.name, 'Elektrik');
      expect(cat.slug, 'elektrik');
      expect(cat.icon, 'electric');
      expect(cat.parentId, 'parent-1');
      expect(cat.sortOrder, 5);
      expect(cat.isActive, isTrue);
      expect(cat.createdAt, DateTime.utc(2026, 6, 10, 12));
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'cat-2',
        'name': 'Tesisat',
        'slug': 'tesisat',
      };

      final cat = Category.fromJson(minimalJson);

      expect(cat.icon, isNull);
      expect(cat.parentId, isNull);
      expect(cat.sortOrder, 0); // default
      expect(cat.isActive, isTrue); // default
      expect(cat.createdAt, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final cat = Category.fromJson(fullJson);

      expect(cat.parentId, 'parent-1');
      expect(cat.sortOrder, 5);
      expect(cat.isActive, isTrue);
      expect(cat.createdAt, isNotNull);
    });

    test('toJson includes all fields', () {
      final cat = Category(
        id: 'cat-1',
        name: 'Elektrik',
        slug: 'elektrik',
      );

      final json = cat.toJson();

      expect(json['id'], 'cat-1');
      expect(json['name'], 'Elektrik');
      expect(json['slug'], 'elektrik');
      expect(json['sort_order'], 0);
      expect(json['is_active'], true);
    });
  });
}
