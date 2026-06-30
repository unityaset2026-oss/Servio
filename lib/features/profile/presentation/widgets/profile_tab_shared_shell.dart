import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';

class ProfileShell extends StatefulWidget {
  const ProfileShell({
    super.key,
    required this.hero,
    required this.children,
    this.onEntered,
  });
  final Widget hero;
  final List<Widget> children;
  final FutureOr<void> Function()? onEntered;

  @override
  State<ProfileShell> createState() => _ProfileShellState();
}

class _ProfileShellState extends State<ProfileShell> {
  bool _entered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entered) return;
    _entered = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(Future<void>.sync(() => widget.onEntered?.call()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth > 480;
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            widget.hero,
            ...widget.children,
            const SizedBox(height: 100),
          ],
        );
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            if (isTablet)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: content,
                ),
              )
            else
              content,
          ],
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════
// HERO
// ═══════════════════════════════════════════════════════

class HeroBase extends StatelessWidget {
  const HeroBase({
    super.key,
    required this.initials,
    required this.name,
    required this.pills,
    this.avatarUrl,
  });

  final String initials;
  final String name;
  final List<Widget> pills;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final screenW = MediaQuery.of(context).size.width;
    final isCompact = screenW < 360;
    final avatarSize = isCompact ? 80.0 : 96.0;
    final nameSize = isCompact ? 20.0 : 24.0;
    final initSize = isCompact ? 26.0 : 32.0;

    return SizedBox(
      height: 248 + top,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 200,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary,
                      Color(0xFF1A2E50),
                      Color(0xFF152640),
                    ],
                  ),
                ),
              ),
              Container(
                height: 48,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF152640), AppColors.surface],
                  ),
                ),
              ),
            ],
          ),
          Positioned.fill(
            top: top,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: avatarSize + 6,
                  height: avatarSize + 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.3),
                        Colors.white.withValues(alpha: 0.05),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(3),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.9),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 32,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: avatarUrl != null
                        ? AppCachedImage(
                            imageUrl: avatarUrl,
                            fit: BoxFit.cover,
                            usePlaceholder: true,
                            placeholder: (context, _) => _AvatarFallback(
                              initials: initials,
                              initSize: initSize,
                            ),
                            errorWidget: (context, _, _) => _AvatarFallback(
                              initials: initials,
                              initSize: initSize,
                            ),
                          )
                        : _AvatarFallback(
                            initials: initials,
                            initSize: initSize,
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 4),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: nameSize,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.4,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs + 2),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: pills,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.initials, required this.initSize});
  final String initials;
  final double initSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, const Color(0xFF234567)],
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontSize: initSize,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
