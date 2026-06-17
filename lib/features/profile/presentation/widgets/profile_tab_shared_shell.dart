import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';



class ProfileShell extends StatelessWidget {
  const ProfileShell({super.key, required this.hero, required this.children});
  final Widget hero;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // On tablets, center content with max width
        final isTablet = constraints.maxWidth > 480;
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            hero,
            const SizedBox(height: AppSpacing.lg),
            ...children,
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
  const HeroBase({super.key, 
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
    final avatarSize = isCompact ? 72.0 : 88.0;
    final nameSize = isCompact ? 20.0 : 22.0;
    final initSize = isCompact ? 24.0 : 30.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Background
        Container(
          height: 250,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, Color(0xFF162942), Color(0xFF0F1F38)],
            ),
          ),
        ),
        // Decorative elements
        Positioned(
          top: -60,
          right: -80,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.04),
                width: 40,
              ),
            ),
          ),
        ),
        Positioned(
          top: 20,
          right: 40,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.secondary.withValues(alpha: 0.15),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        // Content
        Positioned.fill(
          top: top,
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar
                Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: avatarUrl != null
                      ? AppCachedImage(
                          imageUrl: avatarUrl,
                          fit: BoxFit.cover,
                          usePlaceholder: true,
                          placeholder: (context, _) => Container(
                            color: Colors.white.withValues(alpha: 0.1),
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
                          ),
                          errorWidget: (context, _, _) => Container(
                            color: Colors.white.withValues(alpha: 0.1),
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
                          ),
                        )
                      : Container(
                          color: Colors.white.withValues(alpha: 0.1),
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
                        ),
                ),
                const SizedBox(height: AppSpacing.sm + 4),
                // Name
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: nameSize,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.3,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // Pills
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: pills,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════
// AVAILABILITY CARD
// ═══════════════════════════════════════════════════════
