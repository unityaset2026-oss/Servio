import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

class AuthMethodToggle extends StatefulWidget {
  const AuthMethodToggle({
    required this.selectedIndex,
    required this.onChanged,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  State<AuthMethodToggle> createState() => _AuthMethodToggleState();
}

class _AuthMethodToggleState extends State<AuthMethodToggle> {
  static const _icons = [
    Icons.phone_rounded,
    Icons.mail_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [l10n.phoneMethod, l10n.emailMethod];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: List.generate(_icons.length, (index) {
          final isSelected = index == widget.selectedIndex;

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == 0 ? AppSpacing.xxs : 0,
                left: index == 1 ? AppSpacing.xxs : 0,
              ),
              child: _MethodSegment(
                icon: _icons[index],
                label: labels[index],
                isSelected: isSelected,
                onTap: () => widget.onChanged(index),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _MethodSegment extends StatelessWidget {
  const _MethodSegment({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? AppColors.surface : AppColors.textSecondary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: 48,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.neutral,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.transparent,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: foreground,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
