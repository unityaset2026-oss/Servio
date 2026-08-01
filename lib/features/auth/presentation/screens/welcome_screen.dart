import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/auth_hero_art.dart';
import '../widgets/auth_shell.dart';
import '../widgets/legal_links.dart';
import '../widgets/servio_logo.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthShell(
      showBackButton: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const ServioLogo(fontSize: 46),
          const SizedBox(height: AppSpacing.xl),
          AuthHeroArt(
            icon: Icons.handshake_rounded,
            label: l10n.welcomeHeroLabel,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.welcomeTitle,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(letterSpacing: -0.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.welcomeSubtitle,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.go(RoutePaths.login),
              child: Text(l10n.login),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.go(RoutePaths.register),
              child: Text(l10n.createAccount),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const LegalLinks(),
        ],
      ),
    );
  }
}
