import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../domain/provider_verification_status.dart';

class PublicProviderHero extends StatelessWidget {
  const PublicProviderHero({
    super.key,
    required this.initials,
    required this.name,
    required this.title,
    this.avatarUrl,
    required this.verificationStatus,
    required this.isAvailable,
  });

  final String initials;
  final String name;
  final String title;
  final String? avatarUrl;
  final ProviderVerificationStatus verificationStatus;
  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = MediaQuery.of(context).padding.top;
    final compact = MediaQuery.of(context).size.width < 360;
    final avatarSize = compact ? 80.0 : 96.0;
    final nameSize = compact ? 20.0 : 24.0;
    final initSize = compact ? 26.0 : 32.0;

    return Stack(
      children: [
        Column(
          children: [
            Container(
              height: 180 + top,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF11243F), Color(0xFF314866)],
                ),
              ),
            ),
            Container(
              height: 66,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF314866), AppColors.surface],
                ),
              ),
            ),
          ],
        ),
        Positioned.fill(
          top: top,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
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
                          isCircular: true,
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
                      : _AvatarFallback(initials: initials, initSize: initSize),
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
              const SizedBox(height: AppSpacing.xxs),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B2E4A).withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF081427).withValues(alpha: 0.18),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (verificationStatus == ProviderVerificationStatus.approved)
                      _Pill.green(l10n.verifiedProvider),
                    if (isAvailable)
                      _Pill.green(l10n.openForRequests)
                    else
                      _Pill.muted(l10n.closed),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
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
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF234567)],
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

class _Pill extends StatelessWidget {
  const _Pill.green(this.text)
    : bgColor = const Color(0xFF173724),
      textColor = const Color(0xFFB8F5C8),
      borderColor = const Color(0xFF28553A);
  const _Pill.muted(this.text)
    : bgColor = const Color(0x21FFFFFF),
      textColor = const Color(0xE5FFFFFF),
      borderColor = const Color(0x2EFFFFFF);

  final String text;
  final Color bgColor;
  final Color textColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
