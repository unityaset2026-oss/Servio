import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/router/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../domain/corporate_profile.dart';
import '../../domain/profile.dart';
import '../../domain/profile_stats.dart';


import 'profile_tab_provider_body.dart';
import 'profile_tab_shared_shell.dart';
import 'profile_tab_stats.dart';
import 'profile_tab_section.dart';
import 'profile_tab_buttons.dart';
import 'profile_tab_helpers.dart';

class CorporateBody extends StatelessWidget {
  const CorporateBody({super.key, 
    required this.profile,
    required this.corporateProfile,
    required this.stats,
    required this.onLogout,
  });
  final Profile profile;
  final CorporateProfile? corporateProfile;
  final ProfileStats stats;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final companyName = corporateProfile?.companyName ?? profile.fullName;
    final sector = corporateProfile?.sector;
    final address = joinLines([
      corporateProfile?.address ?? profile.address,
      joinParts([
        corporateProfile?.district ?? profile.district,
        corporateProfile?.city ?? profile.city,
      ]),
    ]);

    return ProfileShell(
      hero: CorporateHero(
        name: companyName,
        phone: profile.phone ?? '',
        sector: sector,
        isVerified: corporateProfile?.isVerified ?? false,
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
        EditButton(
          onPressed: () => context.push(
            RoutePaths.profileEdit,
            extra: (profile, corporateProfile),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ProfileSection(
          icon: Icons.business_rounded,
          title: 'İşletme Bilgileri',
          children: [
            const InfoRow(label: 'Adres'),
            const SizedBox(height: AppSpacing.xxs),
            ProfileSub(
              child: Text(
                address.isEmpty ? 'Adres belirtilmemiş' : address,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(
                      Icons.map_rounded,
                      color: AppColors.textMuted,
                      size: 36,
                    ),
                  ),
                  Positioned(
                    right: AppSpacing.sm,
                    bottom: AppSpacing.sm,
                    child: FilledButton.tonalIcon(
                      onPressed: () {},
                      icon: const Icon(Icons.open_in_new_rounded, size: 14),
                      label: const Text(
                        'Haritada Gör',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const InfoRow(label: 'Vergi Bilgileri'),
            const SizedBox(height: AppSpacing.sm),
            DocRow(
              icon: Icons.receipt_long_rounded,
              title:
                  corporateProfile?.taxOffice ?? 'Vergi dairesi belirtilmemiş',
              subtitle:
                  corporateProfile?.taxNumber ?? 'Vergi numarası belirtilmemiş',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ProfileSection(
          icon: Icons.admin_panel_settings_rounded,
          title: 'Yönetim',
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
              title: 'İş Ortaklarım',
              onTap: () => openPlaceholder(context, 'İş Ortaklarım'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ProfileSection(
          icon: Icons.support_rounded,
          title: 'Destek',
          children: [
            MenuRow(
              title: 'Yardım Merkezi',
              onTap: () => openPlaceholder(context, 'Yardım Merkezi'),
            ),
            const ProfileDivider(),
            MenuRow(
              title: 'Sözleşmeler',
              onTap: () => openPlaceholder(context, 'Sözleşmeler'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        LogoutButton(onTap: onLogout),
      ],
    );
  }
}

// ─── CORPORATE HERO ───────────────────────────────────


class CorporateHero extends StatelessWidget {
  const CorporateHero({super.key, 
    required this.name,
    required this.phone,
    required this.isVerified,
    this.sector,
    this.avatarUrl,
  });
  final String name;
  final String phone;
  final String? sector;
  final bool isVerified;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final screenW = MediaQuery.of(context).size.width;
    final compact = screenW < 360;
    final logoSize = compact ? 64.0 : 80.0;
    final nameSize = compact ? 18.0 : 20.0;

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
          Padding(
            padding: EdgeInsets.only(
              top: top + AppSpacing.lg + 8,
              bottom: AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Company logo placeholder
                Container(
                  width: logoSize,
                  height: logoSize,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.15),
                      width: 2,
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
                            color: Colors.white.withValues(alpha: 0.08),
                            child: Icon(
                              Icons.business_rounded,
                              color: Colors.white.withValues(alpha: 0.8),
                              size: logoSize * 0.45,
                            ),
                          ),
                          errorWidget: (context, _, _) => Container(
                            color: Colors.white.withValues(alpha: 0.08),
                            child: Icon(
                              Icons.business_rounded,
                              color: Colors.white.withValues(alpha: 0.8),
                              size: logoSize * 0.45,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.business_rounded,
                          color: Colors.white.withValues(alpha: 0.8),
                          size: logoSize * 0.45,
                        ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Company name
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
                const SizedBox(height: AppSpacing.xxs),
                // Sector
                Text(
                  sector ?? 'Sektör belirtilmemiş',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF8A97B0),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // Phone
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.phone_rounded,
                      size: 13,
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      phone,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.6),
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
                  children: [
                    const ProfilePill.white('KURUMSAL'),
                    if (isVerified) const ProfilePill.green('Doğrulanmış İşletme'),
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

// ─── DOC ROW ──────────────────────────────────────────

