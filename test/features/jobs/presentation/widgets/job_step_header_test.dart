import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/jobs/presentation/widgets/job_step_header.dart';

void main() {
  Widget wrap(Widget widget) => MaterialApp(home: Scaffold(body: widget));

  group('JobStepHeader', () {
    testWidgets('shows step badge with correct numbers', (tester) async {
      await tester.pumpWidget(wrap(const JobStepHeader(
        currentStep: 2,
        totalSteps: 6,
        title: 'Title',
        subtitle: 'Subtitle',
      )));

      expect(find.text('Adım 2 / 6'), findsOneWidget);
    });

    testWidgets('shows title and subtitle', (tester) async {
      await tester.pumpWidget(wrap(const JobStepHeader(
        currentStep: 1,
        totalSteps: 6,
        title: 'Main Title',
        subtitle: 'Main Subtitle',
      )));

      expect(find.text('Main Title'), findsOneWidget);
      expect(find.text('Main Subtitle'), findsOneWidget);
    });

    testWidgets('shows progress bar with correct value', (tester) async {
      await tester.pumpWidget(wrap(const JobStepHeader(
        currentStep: 3,
        totalSteps: 6,
        title: 'Title',
        subtitle: 'Subtitle',
      )));

      final progressIndicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(progressIndicator.value, 0.5); // 3/6
    });

    testWidgets('hides progress bar and step badge when totalSteps == 1', (tester) async {
      await tester.pumpWidget(wrap(const JobStepHeader(
        currentStep: 1,
        totalSteps: 1,
        title: 'Title',
        subtitle: 'Subtitle',
      )));

      expect(find.textContaining('Adım'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });
  });
}
