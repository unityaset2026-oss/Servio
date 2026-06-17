import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/reviews/presentation/widgets/rating_stars.dart';

void main() {
  group('RatingStars', () {
    testWidgets('renders correct number of filled and outline stars', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: RatingStars(rating: 3))),
      );

      expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
      expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(2));
    });

    testWidgets('renders all filled for max rating', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: RatingStars(rating: 5))),
      );

      expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));
      expect(find.byIcon(Icons.star_outline_rounded), findsNothing);
    });

    testWidgets('renders all outline for zero rating', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: RatingStars(rating: 0))),
      );

      expect(find.byIcon(Icons.star_rounded), findsNothing);
      expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(5));
    });

    testWidgets('calls onChanged when a star is tapped', (tester) async {
      int? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RatingStars(
              rating: 0,
              onChanged: (value) => selected = value,
            ),
          ),
        ),
      );

      // Tap the 3rd star (index 2)
      await tester.tap(find.byIcon(Icons.star_outline_rounded).at(2));
      await tester.pump();

      expect(selected, 3);
    });

    testWidgets('uses custom size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: RatingStars(rating: 1, size: 32)),
        ),
      );

      final icon = tester.widget<Icon>(find.byIcon(Icons.star_rounded));
      expect(icon.size, 32);
    });
  });
}
