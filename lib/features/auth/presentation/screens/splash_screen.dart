import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/auth_providers.dart';
import '../navigation/auth_redirector.dart';
import '../widgets/servio_logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _autoStartTimer;
  var _isStarting = false;
  var _initComplete = false;

  @override
  void initState() {
    super.initState();
    _autoStartTimer = Timer(const Duration(seconds: 10), _start);
    _initializeAsync();
  }

  Future<void> _initializeAsync() async {
    try {
      await initializeDateFormatting('tr_TR', null);
    } catch (_) {}
    if (!kIsWeb && AppConfig.fcmEnabled) {
      try {
        await Firebase.initializeApp();
      } catch (_) {}
    }
    if (mounted) {
      setState(() => _initComplete = true);
    }
  }

  @override
  void dispose() {
    _autoStartTimer?.cancel();
    super.dispose();
  }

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
                    'Hizmet ihtiyaçlarınız için güvenli pazaryeri',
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
                      onPressed: _initComplete ? _start : null,
                      child: _initComplete
                          ? const Text('Başla')
                          : const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.surface,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'v1.0',
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(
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

  Future<void> _start() async {
    if (_isStarting || !mounted) return;
    _isStarting = true;
    _autoStartTimer?.cancel();

    final authState = ref.read(authControllerProvider);
    if (authState.isAuthenticated) {
      final handled = await AuthRedirector.goAfterAuth(
        context: context,
        ref: ref,
      );
      if (handled) return;
    }

    if (!mounted) return;
    context.go(AuthRedirector.getTargetLocation(ref));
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
  late final _fade = CurvedAnimation(
    parent: _animation,
    curve: Curves.easeOut,
  );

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
