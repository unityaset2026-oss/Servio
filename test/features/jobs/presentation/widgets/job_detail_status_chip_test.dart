import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/jobs/presentation/widgets/job_detail_status_chip.dart';
import 'package:servio/features/jobs/domain/job_status.dart';

void main() {
  group('JobDetailStatusChip', () {
    testWidgets('renders pending status correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: JobDetailStatusChip(status: JobStatus.pending)),
        ),
      );

      expect(find.text('Bekliyor'), findsOneWidget);
    });

    testWidgets('renders offered status correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: JobDetailStatusChip(status: JobStatus.offered)),
        ),
      );

      expect(find.text('Teklif var'), findsOneWidget);
    });

    testWidgets('renders accepted status correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: JobDetailStatusChip(status: JobStatus.accepted)),
        ),
      );

      expect(find.text('Onaylandı'), findsOneWidget);
    });

    testWidgets('renders inProgress status correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusChip(status: JobStatus.inProgress),
          ),
        ),
      );

      expect(find.text('Devam ediyor'), findsOneWidget);
    });

    testWidgets('renders completed status correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusChip(status: JobStatus.completed),
          ),
        ),
      );

      expect(find.text('Tamamlandı'), findsOneWidget);
    });

    testWidgets('renders cancelled status correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusChip(status: JobStatus.cancelled),
          ),
        ),
      );

      expect(find.text('İptal'), findsOneWidget);
    });

    testWidgets('uses pill border radius', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusChip(status: JobStatus.completed),
          ),
        ),
      );

      final container = tester.widget<Container>(find.byType(Container));
      final boxDecoration = container.decoration as BoxDecoration;
      expect(boxDecoration.borderRadius, isNotNull);
    });
  });
}
