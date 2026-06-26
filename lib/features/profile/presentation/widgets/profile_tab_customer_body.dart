import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/router/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../../../features/srv_points/presentation/controllers/srv_providers.dart';
import '../../domain/profile.dart';
import '../../domain/profile_stats.dart';

import 'profile_tab_shared_shell.dart';
import 'profile_tab_stats.dart';
import 'profile_tab_section.dart';
import 'profile_tab_buttons.dart';
import 'profile_tab_helpers.dart';

class CustomerBody extends StatelessWidget {
  const CustomerBody({super.key, 
    required this.profile,
    required this.stats,
    required this.onLogout,
  });
  final Profile profile;
  final ProfileStats stats;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final initials = getInitials(profile.fullName);

    return ProfileShell(
      hero: CustomerHero(
        initials: initials,
        name: profile.fullName,
        phone: profile.phone ?? '',
        avatarUrl: profile.avatarUrl,
      ),
      children: [
        StatsRow(
          items: [
            (
              Icons.receipt_long_rounded,
              '${stats.totalJobs}',
              'Talepler',
              AppColors.primary,
            ),
            (
              Icons.check_circle_rounded,
              '${stats.completedJobs}',
              'Tamamlanan',
              AppColors.tertiary,
            ),
            (
              Icons.pending_actions_rounded,
              '${stats.activeJobs}',
              'Aktif',
              AppColors.warning,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        const _SrvWalletSection(),
        const SizedBox(height: AppSpacing.lg),
        EditButton(
          onPressed: () => context.push(
            RoutePaths.profileEdit,
            extra: (profile, null),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ProfileSection(
          icon: Icons.person_rounded,
          title: 'Hesabım',
          children: [
            MenuRow(
              title: 'Taleplerim',
              trailing: stats.activeJobs > 0
                  ? ProfileBadge.orange('${stats.activeJobs} Aktif')
                  : null,
              onTap: () =>
                  NavigationShellProvider.of(context)?.goToTab(2),
            ),
            const ProfileDivider(),
            MenuRow(
              title: 'Ödemelerim',
              onTap: () => openPlaceholder(context, 'Ödemelerim'),
            ),
            const ProfileDivider(),
            MenuRow(
              title: 'Favorilerim',
              onTap: () => openPlaceholder(context, 'Favorilerim'),
            ),
            const ProfileDivider(),
            MenuRow(
              title: 'SRV Cüzdanım',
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
          title: 'Uygulama',
          children: [
            MenuRow(
              title: 'Bildirim Ayarları',
              onTap: () => openPlaceholder(context, 'Bildirim Ayarları'),
            ),
            const ProfileDivider(),
            MenuRow(
              title: 'Sözleşmeler',
              onTap: () => openPlaceholder(context, 'Sözleşmeler'),
            ),
            const ProfileDivider(),
            MenuRow(
              title: 'Yardım & Destek',
              onTap: () => openPlaceholder(context, 'Yardım & Destek'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        LogoutButton(onTap: onLogout),
      ],
    );
  }
}

// ─── CUSTOMER HERO ────────────────────────────────────


class CustomerHero extends StatelessWidget {
  const CustomerHero({super.key, 
    required this.initials,
    required this.name,
    required this.phone,
    this.avatarUrl,
  });
  final String initials;
  final String name;
  final String phone;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final screenW = MediaQuery.of(context).size.width;
    final compact = screenW < 360;
    final avatarSize = compact ? 72.0 : 88.0;
    final nameSize = compact ? 20.0 : 22.0;
    final initSize = compact ? 24.0 : 30.0;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF162942), Color(0xFF0F1F38)],
        ),
      ),
      child: Stack(
        children: [
          // Decorative shapes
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
          Padding(
            padding: EdgeInsets.only(
              top: top + AppSpacing.lg + 8,
              bottom: AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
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
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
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
                const SizedBox(height: AppSpacing.md),
                // Name
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: nameSize,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.3,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // Phone
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.phone_rounded,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      phone,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                // Pills
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: const [
                    ProfilePill.white('BİREYSEL'),
                    ProfilePill.green('Doğrulanmış'),
                  ],
                ),
              ],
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
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.secondary, AppColors.primary],
                ),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(
                      Icons.stars_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SRV Cüzdanım',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${wallet.availablePoints} SRV',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Colors.white54,
                    size: 16,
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

// ═══════════════════════════════════════════════════════
// CORPORATE BODY
// ═══════════════════════════════════════════════════════

