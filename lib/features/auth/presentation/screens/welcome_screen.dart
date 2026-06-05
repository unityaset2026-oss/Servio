import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/auth_hero_art.dart';
import '../widgets/auth_shell.dart';
import '../widgets/legal_links.dart';
import '../widgets/servio_logo.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      showBackButton: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const ServioLogo(fontSize: 30),
          const SizedBox(height: AppSpacing.xl),
          const AuthHeroArt(
            icon: Icons.handshake_rounded,
            label: 'Doğru hizmet veren, güvenli ödeme, hızlı çözüm',
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Servio\'ya Hoş Geldiniz',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(letterSpacing: -0.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Bireysel, kurumsal ve acil teknik servis ihtiyaçlarınız için güvenli pazaryeri.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          const _TrustIndicators(),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.go(RoutePaths.login),
              child: const Text('Giriş Yap'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.go(RoutePaths.register),
              child: const Text('Hesap Oluştur'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const LegalLinks(),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => context.go(RoutePaths.profileSetup),
              child: const Text(
                'Profil Kurulumu (Dev)',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustIndicators extends StatelessWidget {
  const _TrustIndicators();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        _TrustChip(
          icon: Icons.verified_rounded,
          label: 'Doğrulanmış',
          color: AppColors.tertiary,
        ),
        SizedBox(width: AppSpacing.sm),
        _TrustChip(
          icon: Icons.lock_rounded,
          label: 'Güvenli Ödeme',
          color: AppColors.primary,
        ),
      ],
    );
  }
}

class _TrustChip extends StatelessWidget {
  const _TrustChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
