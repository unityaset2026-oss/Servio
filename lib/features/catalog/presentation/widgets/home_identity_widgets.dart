import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class HomeServioWordmark extends StatelessWidget {
  const HomeServioWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        text: 'SERV',
        children: [
          TextSpan(
            text: 'IO',
            style: TextStyle(color: AppColors.secondary),
          ),
        ],
      ),
      style: TextStyle(
        color: AppColors.surface,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      ),
    );
  }
}

class HomeRolePill extends StatelessWidget {
  const HomeRolePill({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      backgroundColor: AppColors.surface,
      side: BorderSide.none,
      labelStyle: Theme.of(
        context,
      ).textTheme.labelMedium?.copyWith(color: AppColors.primary),
    );
  }
}
