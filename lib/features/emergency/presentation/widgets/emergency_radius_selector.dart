import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';

class EmergencyRadiusSlider extends StatelessWidget {
  const EmergencyRadiusSlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.radiusLabel(value.toStringAsFixed(1)),
          style: theme.textTheme.bodyMedium,
        ),
        Slider(
          value: value,
          min: 1,
          max: 20,
          divisions: 19,
          activeColor: AppColors.secondary,
          label: '${value.toStringAsFixed(0)} km',
          onChanged: onChanged,
        ),
      ],
    );
  }
}
