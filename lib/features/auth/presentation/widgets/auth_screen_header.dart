import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import 'servio_logo.dart';

class AuthScreenHeader extends StatelessWidget {
  const AuthScreenHeader({
    required this.title,
    required this.subtitle,
    this.showLogo = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLogo) ...[
          const ServioLogo(fontSize: 28),
          const SizedBox(height: AppSpacing.xl),
        ],
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
