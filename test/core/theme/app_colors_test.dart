import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/theme/app_colors.dart';

void main() {
  group('AppColors', () {
    test('semantic colors are concrete Material colors', () {
      final colors = [
        AppColors.primary,
        AppColors.secondary,
        AppColors.tertiary,
        AppColors.neutral,
        AppColors.surface,
        AppColors.surfaceVariant,
        AppColors.text,
        AppColors.textSecondary,
        AppColors.textMuted,
        AppColors.border,
        AppColors.divider,
        AppColors.success,
        AppColors.warning,
        AppColors.error,
        AppColors.shadow,
        AppColors.infoBg,
        AppColors.infoBorder,
      ];

      expect(colors, everyElement(isA<Color>()));
      expect(AppColors.success, AppColors.tertiary);
    });

    test(
      'brand swatches expose nine-step scales with base colors centered',
      () {
        expect(AppColors.primarySwatch, hasLength(9));
        expect(AppColors.secondarySwatch, hasLength(9));
        expect(AppColors.tertiarySwatch, hasLength(9));
        expect(AppColors.primarySwatch[1], AppColors.primary);
        expect(AppColors.secondarySwatch[4], AppColors.secondary);
        expect(AppColors.tertiarySwatch[4], AppColors.tertiary);
      },
    );
  });
}
