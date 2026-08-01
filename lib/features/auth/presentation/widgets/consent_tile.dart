import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class ConsentTile extends StatelessWidget {
  const ConsentTile({
    required this.value,
    required this.text,
    required this.onChanged,
    this.isRequired = false,
    super.key,
  });

  final bool value;
  final String text;
  final bool isRequired;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: value,
      onChanged: (value) => onChanged(value ?? false),
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: AppColors.secondary,
      title: Text(
        isRequired ? '$text *' : text,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
