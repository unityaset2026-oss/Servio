import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

class LoginHintCard extends StatelessWidget {
  const LoginHintCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(Icons.handshake_rounded, color: AppColors.secondary),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Hesabınıza giriş yaparak taleplerinizi ve tekliflerinizi yönetebilirsiniz.',
            ),
          ),
        ],
      ),
    );
  }
}
