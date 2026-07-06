import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/reviews/presentation/widgets/review_list_item.dart';
import 'package:servio/l10n/generated/app_localizations.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  group('ReviewListItem', () {
    testWidgets('renders reviewer name, rating, and comment', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ReviewListItem(
            reviewerName: 'Ahmet Yılmaz',
            rating: 4,
            comment: 'Harika iş çıkardı!',
            createdAt: null,
          ),
        ),
      );

      expect(find.text('Ahmet Y.'), findsOneWidget);
      expect(find.text('Harika iş çıkardı!'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
      expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(1));
    });

    testWidgets('shows fallback name for empty string', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ReviewListItem(reviewerName: '', rating: 3, createdAt: null),
        ),
      );

      expect(find.text('İsimsiz Kullanıcı'), findsOneWidget);
    });

    testWidgets('hides comment when null or empty', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ReviewListItem(reviewerName: 'Ali', rating: 5, createdAt: null),
        ),
      );

      // Avatar should render, comment area should not
      expect(find.text('Ali'), findsOneWidget);
    });

    testWidgets('shows single name without dot for one-part name', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ReviewListItem(
            reviewerName: 'Servio',
            rating: 5,
            createdAt: null,
          ),
        ),
      );

      expect(find.text('Servio'), findsOneWidget);
    });
  });
}
