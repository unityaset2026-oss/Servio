import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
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
    } catch (e) {
      debugPrint('Splash: date formatting init failed: $e');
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
                  ServioLogo(fontSize: screenHeight < 700 ? 58 : 70),
                  const Spacer(flex: 1),
                  Text(
                    context.l10n.splashSubtitle,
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
                          ? Text(context.l10n.start)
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
