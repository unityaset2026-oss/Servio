import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/catalog/presentation/widgets/provider_search_empty_state.dart';

void main() {
  group('ProviderSearchEmptyState', () {
    testWidgets('shows default empty message without filters', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ProviderSearchEmptyState()),
        ),
      );

      expect(find.text('Sonuç bulunamadı'), findsOneWidget);
      expect(
        find.text('Aramanızla ilgili hizmet veren bulunamadı.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);
    });

    testWidgets('shows filter message when filters are active', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ProviderSearchEmptyState(hasFilters: true)),
        ),
      );

      expect(find.text('Filtrelere uygun sonuç bulunamadı'), findsOneWidget);
      expect(find.text('Filtreleri değiştirmeyi deneyin.'), findsOneWidget);
      expect(find.byIcon(Icons.filter_alt_off_rounded), findsOneWidget);
    });
  });
}
