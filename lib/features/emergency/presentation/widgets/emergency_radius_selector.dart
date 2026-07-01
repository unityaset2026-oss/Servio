import 'package:flutter/material.dart';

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
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Usta Arama Mesafesi: ${value.toStringAsFixed(1)} km',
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
