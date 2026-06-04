import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

class LoginHintCard extends StatelessWidget {
  const LoginHintCard({required this.isProvider, super.key});

  final bool isProvider;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isProvider ? AppColors.infoBg : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: isProvider
            ? Border.all(color: AppColors.infoBorder)
            : null,
      ),
      child: Row(
        children: [
          Icon(
            isProvider ? Icons.verified_user_rounded : Icons.handshake_rounded,
            color: isProvider ? AppColors.primary : AppColors.secondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              isProvider
                  ? 'Hizmet veren hesabınız admin onayından sonra aktifleşir.'
                  : 'Bireysel veya kurumsal taleplerinizi tek hesapla yönetebilirsiniz.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
