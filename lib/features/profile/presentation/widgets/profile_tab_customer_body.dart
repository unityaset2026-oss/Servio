import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/router/app_shell.dart';
import '../../../../core/services/fcm_initializer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../features/reviews/domain/received_reviews_args.dart';
import '../../../../features/reviews/domain/review.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../../../features/srv_points/presentation/controllers/srv_providers.dart';
import '../../domain/profile.dart';
import '../../domain/profile_stats.dart';

import 'profile_tab_shared_shell.dart';
import 'profile_tab_stats.dart';
import 'profile_tab_section.dart';
import 'profile_tab_buttons.dart';
import 'profile_tab_helpers.dart';
import 'profile_language_selector.dart';

class CustomerBody extends ConsumerWidget {
  const CustomerBody({
    super.key,
    required this.profile,
    required this.stats,
    required this.onLogout,
    required this.onDeleteAccount,
  });
  final Profile profile;
  final ProfileStats stats;
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initials = getInitials(profile.fullName);
    final l10n = context.l10n;

    return ProfileShell(
      hero: CustomerHero(initials: initials, avatarUrl: profile.avatarUrl),
      onEntered: () => requestNotificationPermissionForCurrentUser(ref),
      children: [
        StatsRow(
          items: [
            (Icons.receipt_long_rounded, '0', l10n.requests, AppColors.primary),
            (
              Icons.check_circle_rounded,
              '0',
              l10n.completed,
              AppColors.tertiary,
            ),
            (
              Icons.pending_actions_rounded,
              '0',
              l10n.active,
              AppColors.warning,
            ),
          ],
          values: [
            '${stats.totalJobs}',
            '${stats.completedJobs}',
            '${stats.activeJobs}',
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        ProfileSection(
          icon: Icons.star_rounded,
          title: l10n.review,
          children: [
            MenuRow(
              title: 'Bana yapılan değerlendirmeler',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stats.totalReviews > 0
                        ? '${stats.avgRating.toStringAsFixed(1)} (${l10n.reviewCount(stats.totalReviews)})'
                        : l10n.noneYet,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
              onTap: () => context.push(
                RoutePaths.receivedReviews,
                extra: ReceivedReviewsArgs(
                  revieweeId: profile.id,
                  targetType: ReviewTargetType.customer,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        const _SrvWalletSection(),
        const SizedBox(height: AppSpacing.lg),
        EditButton(
          onPressed: () => context.push(RoutePaths.profileEdit, extra: profile),
        ),
        const SizedBox(height: AppSpacing.lg),
        ProfileSection(
          icon: Icons.person_rounded,
          title: l10n.myAccount,
          children: [
            MenuRow(
              title: l10n.myRequests,
              trailing: stats.activeJobs > 0
                  ? ProfileBadge.orange('${stats.activeJobs} ${l10n.active}')
                  : null,
              onTap: () => NavigationShellProvider.of(context)?.goToTab(2),
            ),
            const ProfileDivider(),
            MenuRow(
              title: l10n.srvWallet,
              trailing: const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              onTap: () => context.push(RoutePaths.srvWallet),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ProfileSection(
          icon: Icons.settings_rounded,
          title: context.l10n.appSettings,
          children: [
            ProfileLanguageSelector(profile: profile),
            const ProfileDivider(),
            MenuRow(
              title: l10n.notificationSettings,
              onTap: () => context.push(RoutePaths.notificationSettings),
            ),
            const ProfileDivider(),
            MenuRow(
              title: l10n.helpAndSupport,
              onTap: () => openPlaceholder(context, l10n.helpAndSupport),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        LogoutButton(onTap: onLogout),
        const SizedBox(height: AppSpacing.sm),
        DeleteAccountButton(onTap: onDeleteAccount),
      ],
    );
  }
}

// ─── CUSTOMER HERO ────────────────────────────────────

class CustomerHero extends StatelessWidget {
  const CustomerHero({super.key, required this.initials, this.avatarUrl});
  final String initials;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final screenW = MediaQuery.of(context).size.width;
    final compact = screenW < 360;
    final avatarSize = compact ? 80.0 : 96.0;
    final initSize = compact ? 26.0 : 32.0;
    final heroHeight = top + (compact ? 160.0 : 188.0);

    return SizedBox(
      height: heroHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: heroHeight,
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
            ],
          ),
          Positioned.fill(
            top: top,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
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
                              isCircular: true,
                              usePlaceholder: true,
                              placeholder: (context, _) => Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.primary,
                                      Color(0xFF234567),
                                    ],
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
                              ),
                              errorWidget: (context, _, _) => Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.primary,
                                      Color(0xFF234567),
                                    ],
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
                              ),
                            )
                          : Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primary,
                                    Color(0xFF234567),
                                  ],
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
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── SRV WALLET CARD ──────────────────────────────────────

class _SrvWalletSection extends ConsumerWidget {
  const _SrvWalletSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAsync = ref.watch(customerWalletProvider);

    return walletAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (wallet) {
        if (wallet == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: GestureDetector(
            onTap: () => context.push(RoutePaths.srvWallet),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFB366), AppColors.secondary],
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(
                      Icons.stars_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.srvWallet,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${wallet.availablePoints} SRV',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white70,
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
