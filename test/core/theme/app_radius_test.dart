import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/theme/app_radius.dart';

void main() {
  group('AppRadius', () {
    test('scale is positive and increasing', () {
      final values = [
        AppRadius.xs,
        AppRadius.sm,
        AppRadius.md,
        AppRadius.lg,
        AppRadius.xl,
        AppRadius.pill,
      ];

      expect(values, everyElement(isPositive));
      for (var i = 1; i < values.length; i++) {
        expect(values[i], greaterThan(values[i - 1]));
      }
    });
  });
}
