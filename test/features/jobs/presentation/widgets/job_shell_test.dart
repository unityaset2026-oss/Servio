import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/jobs/presentation/widgets/job_shell.dart';

void main() {
  Widget wrap(Widget widget) => MaterialApp(home: widget);

  group('JobShell', () {
    testWidgets('shows close button when showBackButton is true', (tester) async {
      await tester.pumpWidget(wrap(const JobShell(
        showBackButton: true,
        child: Text('Child'),
      )));

      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    });

    testWidgets('hides app bar when showBackButton is false', (tester) async {
      await tester.pumpWidget(wrap(const JobShell(
        showBackButton: false,
        child: Text('Child'),
      )));

      expect(find.byType(AppBar), findsNothing);
    });

    testWidgets('constrains content width to max 480', (tester) async {
      await tester.pumpWidget(wrap(const JobShell(
        child: Text('Child'),
      )));

      // Find the ConstrainedBox that is a descendant of JobShell and has the specific constraint
      final finder = find.byWidgetPredicate(
        (widget) => widget is ConstrainedBox && widget.constraints.maxWidth == 480,
      );
      
      expect(finder, findsOneWidget);
    });

    testWidgets('renders child widget', (tester) async {
      await tester.pumpWidget(wrap(const JobShell(
        child: Text('Expected Child'),
      )));

      expect(find.text('Expected Child'), findsOneWidget);
    });
  });
}
