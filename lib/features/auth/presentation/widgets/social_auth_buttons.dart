import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

class SocialAuthButtons extends StatelessWidget {
  const SocialAuthButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(
                'veya',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: () {
            // TODO: Supabase Google OAuth
          },
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: AppColors.text,
            side: const BorderSide(color: AppColors.border),
          ),
          icon: const FaIcon(FontAwesomeIcons.google, color: Color(0xFF4285F4)),
          label: const Text('Google ile devam et'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: () {
            // TODO: Supabase Apple OAuth
          },
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: AppColors.text,
            side: const BorderSide(color: AppColors.border),
          ),
          icon: const FaIcon(FontAwesomeIcons.apple, color: AppColors.text),
          label: const Text('Apple ile devam et'),
        ),
      ],
    );
  }
}
