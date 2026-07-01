import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/jobs/presentation/widgets/job_detail_info_row.dart';

void main() {
  group('JobDetailInfoRow', () {
    testWidgets('renders label and trailing widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JobDetailInfoRow('Test Label', const Text('Test Value')),
          ),
        ),
      );

      expect(find.text('Test Label'), findsOneWidget);
      expect(find.text('Test Value'), findsOneWidget);
    });

    testWidgets('renders with icon trailing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JobDetailInfoRow(
              'Status',
              const Icon(Icons.check, key: Key('status_icon')),
            ),
          ),
        ),
      );

      expect(find.text('Status'), findsOneWidget);
      expect(find.byKey(const Key('status_icon')), findsOneWidget);
    });

    testWidgets('label has fixed width of 120', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: JobDetailInfoRow('Label', const Text('Value'))),
        ),
      );

      final sizedBox = tester.widget<SizedBox>(
        find.byWidgetPredicate((w) => w is SizedBox && w.width == 120),
      );
      expect(sizedBox.width, 120);
    });
  });
}
