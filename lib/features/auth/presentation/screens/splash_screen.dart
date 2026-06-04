import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/servio_logo.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.isLight = false});

  final bool isLight;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isLight ? AppColors.background : AppColors.primary;
    final foregroundColor = isLight ? AppColors.primary : AppColors.surface;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.go(
                    isLight ? RoutePaths.splash : RoutePaths.splashLight,
                  ),
                  child: Text(isLight ? 'Koyu tema' : 'Açık tema'),
                ),
              ),
              const Spacer(),
              _SplashMark(isLight: isLight),
              const SizedBox(height: AppSpacing.xl),
              ServioLogo(
                color: foregroundColor,
                accentColor: AppColors.secondary,
                fontSize: 42,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Teknik servis ihtiyaçlarınız için güvenli pazaryeri',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: foregroundColor.withValues(alpha: 0.82),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go(RoutePaths.onboarding),
                  child: const Text('Başla'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'v1.0',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: foregroundColor.withValues(alpha: 0.62),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashMark extends StatelessWidget {
  const _SplashMark({required this.isLight});

  final bool isLight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      height: 148,
      decoration: BoxDecoration(
        color: isLight
            ? AppColors.surface
            : AppColors.surface.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: isLight
              ? AppColors.divider
              : AppColors.surface.withValues(alpha: 0.16),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.location_on_rounded,
            color: AppColors.secondary.withValues(alpha: 0.18),
            size: 108,
          ),
          Container(
            width: 78,
            height: 78,
            decoration: const BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.handyman_rounded,
              color: AppColors.surface,
              size: 38,
            ),
          ),
        ],
      ),
    );
  }
}
