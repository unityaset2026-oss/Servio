import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/router/route_guards.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../profile/presentation/screens/corporate_profile_screen.dart';
import '../../../profile/presentation/screens/provider_profile_screen.dart';
import '../controllers/onboarding_controller.dart';
import '../controllers/auth_providers.dart';
import '../widgets/servio_logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  const Spacer(flex: 5),
                  _SplashMark(screenHeight: screenHeight),
                  const Spacer(flex: 1),
                  const ServioLogo(
                    color: AppColors.surface,
                    accentColor: AppColors.secondary,
                    fontSize: 42,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Teknik servis ihtiyaçlarınız için güvenli pazaryeri',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.surface.withValues(alpha: 0.82),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(flex: 4),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _start,
                      child: const Text('Başla'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // --- TEST BUTTONS (kaldirilacak) ---
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfileScreen())),
                    child: const Text('Test: Bireysel Profil',
                      style: TextStyle(color: Color(0xFF8A97B0), fontSize: 13)),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CorporateProfileScreen())),
                    child: const Text('Test: Kurumsal Profil',
                      style: TextStyle(color: Color(0xFF8A97B0), fontSize: 13)),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProviderProfileScreen())),
                    child: const Text('Test: Hizmet Veren Profil',
                      style: TextStyle(color: Color(0xFF8A97B0), fontSize: 13)),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'v1.0',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.surface.withValues(alpha: 0.62),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _start() {
    final authState = ref.read(authControllerProvider);

    // Authenticated users skip onboarding
    if (authState.isAuthenticated) {
      final hasSeenOnboarding = ref.read(onboardingControllerProvider);
      if (!hasSeenOnboarding) {
        ref.read(onboardingControllerProvider.notifier).complete();
      }
      _goToNext();
      return;
    }

    final hasSeenOnboarding = ref.read(onboardingControllerProvider);
    if (!hasSeenOnboarding) {
      context.go(RoutePaths.onboarding);
      return;
    }

    context.go(RoutePaths.welcome);
  }

  void _goToNext() {
    final profileState = ref.read(profileSetupControllerProvider);
    if (profileState.isStatusLoading) {
      context.go(RoutePaths.welcome);
      return;
    }

    if (profileState.providerVerificationStatus != null &&
        !profileState.isCompleted) {
      context.go(RoutePaths.providerApplicationStatus);
      return;
    }

    if (!profileState.isCompleted) {
      context.go(RoutePaths.profileSetup);
      return;
    }

    context.go(RouteGuards.homeForRole(profileState.selectedRole));
  }
}

class _SplashMark extends StatefulWidget {
  const _SplashMark({required this.screenHeight});

  final double screenHeight;

  @override
  State<_SplashMark> createState() => _SplashMarkState();
}

class _SplashMarkState extends State<_SplashMark>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  late final _scale = CurvedAnimation(
    parent: _animation,
    curve: Curves.elasticOut,
  );
  late final _fade = CurvedAnimation(parent: _animation, curve: Curves.easeOut);

  @override
  void initState() {
    super.initState();
    _animation.forward();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = (widget.screenHeight * 0.18).clamp(120.0, 180.0);
    final innerSize = size * 0.53;
    final iconSize = size * 0.73;
    final smallIconSize = size * 0.26;

    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: AppColors.surface.withValues(alpha: 0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 40,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.location_on_rounded,
                color: AppColors.secondary.withValues(alpha: 0.18),
                size: iconSize,
              ),
              Container(
                width: innerSize,
                height: innerSize,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.handyman_rounded,
                  color: AppColors.surface,
                  size: smallIconSize,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
