import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/catalog/presentation/widgets/home_category_chips.dart';

void main() {
  testWidgets(
    'HomeCategoryChips renders horizontal categories and handles tap',
    (tester) async {
      var tappedCategory = '';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeCategoryChips(
              categories: [
                HomeCategoryChip(
                  label: 'Elektrik',
                  icon: Icons.electrical_services_rounded,
                  onTap: () => tappedCategory = 'Elektrik',
                ),
                const HomeCategoryChip(
                  label: 'Tesisat',
                  icon: Icons.plumbing_rounded,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(ListView), findsOneWidget);
      expect(find.text('Elektrik'), findsOneWidget);
      expect(find.text('Tesisat'), findsOneWidget);

      await tester.tap(find.text('Elektrik'));
      await tester.pump();

      expect(tappedCategory, 'Elektrik');
    },
  );
}
