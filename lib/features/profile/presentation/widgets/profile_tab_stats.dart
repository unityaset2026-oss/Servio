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
  const StatCard({super.key, 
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
        final iconSize = tiny ? 18.0 : 22.0;
        final valSize = tiny ? 15.0 : 18.0;
        final labelSize = tiny ? 10.0 : 11.0;
        return Container(
          padding: EdgeInsets.symmetric(
            vertical: tiny ? AppSpacing.sm : AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: iconSize),
              const SizedBox(height: AppSpacing.sm),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: valSize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: labelSize,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                  height: 1.2,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}


