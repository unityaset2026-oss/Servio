import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/offers/presentation/widgets/offer_detail_stat.dart';

void main() {
  group('OfferDetailStat', () {
    testWidgets('renders icon, label, and value', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OfferDetailStat(
              icon: Icons.star,
              label: 'Rating',
              value: '4.5',
            ),
          ),
        ),
      );

      expect(find.text('Rating'), findsOneWidget);
      expect(find.text('4.5'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('renders with different icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OfferDetailStat(
              icon: Icons.attach_money,
              label: 'Price',
              value: '₺500',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.attach_money), findsOneWidget);
      expect(find.text('Price'), findsOneWidget);
      expect(find.text('₺500'), findsOneWidget);
    });
  });
}
