import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/auth_hero_art.dart';
import '../widgets/auth_shell.dart';
import '../widgets/servio_logo.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      showBackButton: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Bireysel, kurumsal ve acil teknik servis ihtiyaçlarınız için güvenli pazaryeri.',
            style: Theme.of(context).textTheme.bodyLarge,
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
          const _SocialButtons(),
          const SizedBox(height: AppSpacing.lg),
          Text.rich(
            TextSpan(
              text: 'Devam ederek ',
              children: [
                TextSpan(
                  text: 'KVKK Aydınlatma Metni',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                const TextSpan(text: ' ve '),
                TextSpan(
                  text: 'Kullanıcı Sözleşmesi',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                const TextSpan(text: '\'ni kabul etmiş olursunuz.'),
              ],
            ),
            style: Theme.of(context).textTheme.labelMedium,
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
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: const [
        _TrustChip(icon: Icons.verified_rounded, label: 'Doğrulanmış'),
        _TrustChip(icon: Icons.lock_rounded, label: 'Güvenli Ödeme'),
        _TrustChip(icon: Icons.emergency_share_rounded, label: 'Acil Servis'),
      ],
    );
  }
}

class _TrustChip extends StatelessWidget {
  const _TrustChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.tertiary),
          const SizedBox(width: AppSpacing.xxs),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _SocialButtons extends StatelessWidget {
  const _SocialButtons();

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
          onPressed: () {},
          icon: const Icon(Icons.g_mobiledata_rounded),
          label: const Text('Google ile devam et'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.apple_rounded),
          label: const Text('Apple ile devam et'),
        ),
      ],
    );
  }
}
