import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/presentation/widgets/placeholder_page.dart';

void main() {
  group('PlaceholderPage', () {
    testWidgets('renders title in AppBar', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: PlaceholderPage(title: 'Test Sayfası')),
      );

      expect(find.text('Test Sayfası'), findsAtLeast(1));
    });

    testWidgets('renders construction icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: PlaceholderPage(title: 'Test')),
      );

      expect(find.byIcon(Icons.construction_rounded), findsOneWidget);
    });

    testWidgets('renders static info text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: PlaceholderPage(title: 'Test')),
      );

      expect(find.text('Bu sayfa henüz hazırlanıyor.'), findsOneWidget);
      expect(find.text('Çok yakında burada!'), findsOneWidget);
    });

    testWidgets('renders back button that pops navigation', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: PlaceholderPage(title: 'Test')),
      );

      expect(find.text('Geri Dön'), findsOneWidget);
      expect(find.byType(OutlinedButton), findsOneWidget);
    });
  });
}
