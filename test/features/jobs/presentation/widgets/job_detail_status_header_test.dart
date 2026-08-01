import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/jobs/presentation/widgets/job_detail_status_header.dart';
import 'package:servio/features/jobs/domain/job_status.dart';

void main() {
  group('JobDetailStatusHeader', () {
    testWidgets('renders status label for pending', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusHeader(status: JobStatus.pending),
          ),
        ),
      );

      expect(find.text('Teklif Bekleniyor'), findsOneWidget);
    });

    testWidgets('renders status label for offered', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusHeader(status: JobStatus.offered),
          ),
        ),
      );

      expect(find.text('Teklifler Alındı'), findsOneWidget);
    });

    testWidgets('renders status label for accepted', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusHeader(status: JobStatus.accepted),
          ),
        ),
      );

      expect(find.text('Onaylandı'), findsOneWidget);
    });

    testWidgets('renders status label for inProgress', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusHeader(status: JobStatus.inProgress),
          ),
        ),
      );

      expect(find.text('Devam Ediyor'), findsOneWidget);
    });

    testWidgets('renders status label for completed', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusHeader(status: JobStatus.completed),
          ),
        ),
      );

      expect(find.text('Tamamlandı'), findsOneWidget);
    });

    testWidgets('renders status label for cancelled', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusHeader(status: JobStatus.cancelled),
          ),
        ),
      );

      expect(find.text('İptal Edildi'), findsOneWidget);
    });

    testWidgets('does not show cancel button when showCancel is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusHeader(
              status: JobStatus.pending,
              showCancel: false,
            ),
          ),
        ),
      );

      expect(find.text('İptal'), findsNothing);
    });

    testWidgets('shows cancel button when showCancel is true', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobDetailStatusHeader(
              status: JobStatus.pending,
              showCancel: true,
            ),
          ),
        ),
      );

      expect(find.text('İptal'), findsOneWidget);
    });

    testWidgets('cancel button calls onCancel when pressed', (tester) async {
      var cancelled = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JobDetailStatusHeader(
              status: JobStatus.pending,
              showCancel: true,
              onCancel: () => cancelled = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('İptal'));
      expect(cancelled, true);
    });
  });
}
