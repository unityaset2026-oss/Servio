import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/theme/app_spacing.dart';

void main() {
  group('AppSpacing', () {
    test('scale is positive and increasing', () {
      final values = [
        AppSpacing.xxs,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xxl,
      ];

      expect(values, everyElement(isPositive));
      for (var i = 1; i < values.length; i++) {
        expect(values[i], greaterThan(values[i - 1]));
      }
    });
  });
}
