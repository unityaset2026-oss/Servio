import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';



class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.items, this.values});
  final List<(IconData, String, String, Color)> items;
  final List<String>? values;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 380;
        final gap = wide ? AppSpacing.sm : AppSpacing.xs;
        final hPad = wide ? AppSpacing.lg : AppSpacing.md;
        final children = <Widget>[];
        for (var i = 0; i < items.length; i++) {
          if (i > 0) children.add(SizedBox(width: gap));
          children.add(
            Expanded(
              child: StatCard(
                icon: items[i].$1,
                value: values != null ? values![i] : items[i].$2,
                label: items[i].$3,
                color: items[i].$4,
              ),
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: Row(children: children),
        );
      },
    );
  }
}


class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tiny = constraints.maxWidth < 100;
        final iconSize = tiny ? 16.0 : 18.0;
        final valSize = tiny ? 17.0 : 20.0;
        final labelSize = tiny ? 10.0 : 11.0;

        return Container(
          padding: EdgeInsets.symmetric(
            vertical: tiny ? AppSpacing.sm + 2 : AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: color.withValues(alpha: 0.12),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: tiny ? 36.0 : 42.0,
                height: tiny ? 36.0 : 42.0,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: color, size: iconSize),
              ),
              const SizedBox(height: AppSpacing.sm),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: valSize,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                    letterSpacing: -0.3,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: labelSize,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                  letterSpacing: 0.2,
                  height: 1.15,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
