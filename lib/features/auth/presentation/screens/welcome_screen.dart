import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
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
        ],
      ),
    );
  }
}
