import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/catalog/domain/category.dart';
import 'package:servio/features/catalog/presentation/widgets/category_icon_resolver.dart';

void main() {
  test('categoryIconFor maps seeded category icon keys', () {
    const cases = <({String slug, String icon, IconData expected})>[
      (
        slug: 'elektrik',
        icon: 'bolt',
        expected: Icons.electrical_services_rounded,
      ),
      (
        slug: 'su-tesisati',
        icon: 'water_drop',
        expected: Icons.plumbing_rounded,
      ),
      (slug: 'klima', icon: 'ac_unit', expected: Icons.ac_unit_rounded),
      (
        slug: 'kombi-isitma',
        icon: 'fireplace',
        expected: Icons.local_fire_department_rounded,
      ),
      (
        slug: 'boyaci',
        icon: 'format_paint',
        expected: Icons.format_paint_rounded,
      ),
      (
        slug: 'mobilya-montaj',
        icon: 'carpenter',
        expected: Icons.carpenter_rounded,
      ),
      (slug: 'cilingir', icon: 'key', expected: Icons.key_rounded),
      (slug: 'camci', icon: 'window', expected: Icons.window_rounded),
      (
        slug: 'tadilat',
        icon: 'construction',
        expected: Icons.construction_rounded,
      ),
      (slug: 'bahce', icon: 'yard', expected: Icons.yard_rounded),
      (
        slug: 'temizlik',
        icon: 'cleaning_services',
        expected: Icons.cleaning_services_rounded,
      ),
      (
        slug: 'nakliye',
        icon: 'local_shipping',
        expected: Icons.local_shipping_rounded,
      ),
      (
        slug: 'elektronik-tamiri',
        icon: 'devices',
        expected: Icons.devices_other_rounded,
      ),
      (slug: 'beyaz-esya', icon: 'kitchen', expected: Icons.kitchen_rounded),
      (
        slug: 'bilgisayar-it',
        icon: 'computer',
        expected: Icons.computer_rounded,
      ),
    ];

    for (final item in cases) {
      final category = Category(
        id: item.slug,
        name: item.slug,
        slug: item.slug,
        icon: item.icon,
      );

      expect(categoryIconFor(category), item.expected, reason: item.slug);
    }
  });
}
