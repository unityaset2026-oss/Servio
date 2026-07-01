import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

class SrvDisclosureBanner extends StatelessWidget {
  const SrvDisclosureBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.infoBorder),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primary),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'SRV Puan nakde çevrilemez, yalnızca Servio içinde '
              'indirim ve avantajlar için kullanılır.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.primary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SrvEmptyState extends StatelessWidget {
  const SrvEmptyState({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 56, color: AppColors.textMuted.withValues(alpha: 0.5)),
        const SizedBox(height: AppSpacing.md),
        Text(
          text,
          style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class SrvInfoNotice extends StatelessWidget {
  const SrvInfoNotice({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.infoBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.primary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SrvNonCashDisclosure extends StatelessWidget {
  const SrvNonCashDisclosure({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'SRV Puan nakde çevrilemez, yalnızca Servio içinde indirim ve '
      'avantajlar için kullanılır.',
      style: TextStyle(
        fontSize: 11,
        color: AppColors.textMuted,
        fontStyle: FontStyle.italic,
      ),
      textAlign: TextAlign.center,
    );
  }
}

class SrvHoldNotice extends StatelessWidget {
  const SrvHoldNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return const SrvInfoNotice(
      icon: Icons.hourglass_bottom_rounded,
      message:
          'SRV puanlarınız hizmet veren onayına kadar bekletilmektedir. '
          'Hizmet veren onayladıktan sonra kullanılabilir bakiyenize '
          'eklenecektir.',
    );
  }
}
