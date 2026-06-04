import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import 'servio_logo.dart';

class AuthShell extends StatelessWidget {
  const AuthShell({
    required this.child,
    super.key,
    this.showBackButton = true,
    this.backgroundColor = AppColors.background,
    this.showLogoInAppBar = false,
    this.fallbackRoute,
  });

  final Widget child;
  final bool showBackButton;
  final Color backgroundColor;
  final bool showLogoInAppBar;
  final String? fallbackRoute;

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
      appBar: showBackButton
          ? AppBar(
              backgroundColor: backgroundColor,
              foregroundColor: AppColors.primary,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => _handleBack(context),
              ),
              title: showLogoInAppBar
                  ? const ServioLogo(fontSize: 20)
                  : null,
              centerTitle: showLogoInAppBar ? true : null,
            )
          : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
