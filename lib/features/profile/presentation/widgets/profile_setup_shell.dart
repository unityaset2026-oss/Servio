import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/widgets/servio_logo.dart';

class ProfileSetupShell extends StatelessWidget {
  const ProfileSetupShell({
    required this.child,
    super.key,
    this.showBackButton = true,
    this.fallbackRoute,
    this.backgroundColor = AppColors.background,
    this.showLogo = false,
  });

  final Widget child;
  final bool showBackButton;
  final String? fallbackRoute;
  final Color backgroundColor;
  final bool showLogo;

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else if (fallbackRoute != null) {
      context.go(fallbackRoute!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: showBackButton || showLogo
          ? AppBar(
              backgroundColor: backgroundColor,
              foregroundColor: AppColors.primary,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: showBackButton
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => _handleBack(context),
                    )
                  : null,
              title: showLogo ? const ServioLogo(fontSize: 20) : null,
              centerTitle: showLogo,
            )
          : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
