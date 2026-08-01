import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/shared/widgets/static_map_preview.dart';

void main() {
  group('StaticMapPreview', () {
    testWidgets('renders fallback when no API key', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StaticMapPreview(latitude: 41.0, longitude: 29.0),
          ),
        ),
      );

      expect(find.byIcon(Icons.map_outlined), findsOneWidget);
      expect(find.text('Haritada Görüntüle'), findsOneWidget);
    });

    testWidgets('renders with custom width and height', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StaticMapPreview(
              latitude: 41.0,
              longitude: 29.0,
              width: 300,
              height: 200,
            ),
          ),
        ),
      );

      expect(find.byType(StaticMapPreview), findsOneWidget);
    });

    testWidgets('renders with city and district', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StaticMapPreview(
              latitude: 41.0,
              longitude: 29.0,
              city: 'İstanbul',
              district: 'Kadıköy',
            ),
          ),
        ),
      );

      expect(find.byType(StaticMapPreview), findsOneWidget);
    });
  });
}
