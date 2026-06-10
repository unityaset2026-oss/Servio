import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../domain/corporate_profile.dart';
import '../../domain/profile.dart';
import '../../domain/profile_stats.dart';
import '../../domain/provider_document.dart';
import '../../domain/provider_payment_details.dart';
import '../../domain/provider_profile.dart';
import '../../domain/provider_verification_status.dart';
import '../controllers/profile_providers.dart';
import '../controllers/profile_view_providers.dart';
import 'placeholder_page.dart';

// ─── PUBLIC WIDGETS ───────────────────────────────────

class CustomerProfileTab extends ConsumerWidget {
  const CustomerProfileTab({super.key, this.isCorporate = false});
  final bool isCorporate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final uid = auth.session?.user.id;
    if (uid == null) return const _Skeleton();

    final async = ref.watch(profileViewProvider(uid));
    return async.when(
      loading: () => const _Skeleton(),
      error: (_, _) => const _Error(),
      data: (s) {
        if (s.profile == null) return const _Error();
        final showCorporate = isCorporate ||
            s.profile!.customerType == 'corporate';
        return showCorporate
            ? _CorporateBody(
                profile: s.profile!,
                corporateProfile: s.corporateProfile,
                stats: s.customerStats,
                onLogout: () => _logout(context, ref),
              )
            : _CustomerBody(
                profile: s.profile!,
                stats: s.customerStats,
                onLogout: () => _logout(context, ref),
              );
      },
    );
  }
}

class ProviderProfileTab extends ConsumerWidget {
  const ProviderProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final uid = auth.session?.user.id;
    if (uid == null) return const _Skeleton();

    final async = ref.watch(profileViewProvider(uid));
    return async.when(
      loading: () => const _Skeleton(),
      error: (_, _) => const _Error(),
      data: (s) => s.profile != null
          ? _ProviderBody(
              profile: s.profile!,
              pp: s.providerProfile,
              categoryName: s.categoryName,
              paymentDetails: s.providerPaymentDetails,
              documents: s.providerDocuments,
              portfolioImageUrls: s.providerPortfolioImageUrls,
              onAvailabilityChanged: s.providerProfile == null
                  ? null
                  : (value) async {
                      final result = await ref
                          .read(profileRepositoryProvider)
                          .updateProviderAvailability(
                            providerProfileId: s.providerProfile!.id,
                            isAvailable: value,
                          );
                      final didUpdate = result.when(
                        success: (_) => true,
                        failure: (_) => false,
                      );
                      if (didUpdate) {
                        ref.invalidate(profileViewProvider(uid));
                      }
                      return didUpdate;
                    },
              onLogout: () => _logout(context, ref),
            )
          : const _Error(),
    );
  }
}

Future<void> _logout(BuildContext context, WidgetRef ref) async {
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(ctx).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Drag handle ──
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                // ── Warning icon ──
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.error,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // ── Title ──
                const Text(
                  'Çıkış yapmak üzeresiniz',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                // ── Subtitle ──
                const Text(
                  'Hesabınızdan çıktığınızda bildirimleriniz ve aktif teklifleriniz etkilenmez. Tekrar giriş yaparak hesabınıza dönebilirsiniz.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                // ── Logout button (destructive primary) ──
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded, size: 20),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          'Çıkış Yap',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // ── Cancel button ──
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                    ),
                    child: const Text(
                      'Vazgeç',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  if (confirmed != true) return;
  if (!context.mounted) return;

  final r = GoRouter.of(context);
  final success = await ref.read(authControllerProvider.notifier).signOut();

  if (!context.mounted) return;

  if (success) {
    r.go(RoutePaths.welcome);
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Çıkış yapılırken bir hata oluştu. Tekrar deneyin.'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        backgroundColor: AppColors.error,
      ),
    );
  }
}

void _openPlaceholder(BuildContext context, String title) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => PlaceholderPage(title: title)));
}

// ─── RESPONSIVE HELPERS ──────────────────────────────

double _rw(BuildContext context) => MediaQuery.of(context).size.width;

double _padH(BuildContext context) =>
    _rw(context) > 400 ? AppSpacing.lg : AppSpacing.md;

double _padCardH(BuildContext context) =>
    _rw(context) > 400 ? AppSpacing.lg : AppSpacing.md;

double _indent(BuildContext context) => _rw(context) > 400 ? 62.0 : 48.0;

// ═══════════════════════════════════════════════════════
// CUSTOMER BODY
// ═══════════════════════════════════════════════════════

class _CustomerBody extends StatelessWidget {
  const _CustomerBody({
    required this.profile,
    required this.stats,
    required this.onLogout,
  });
  final Profile profile;
  final ProfileStats stats;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final initials = _initials(profile.fullName);

    return _ProfileShell(
      hero: _CustomerHero(
        initials: initials,
        name: profile.fullName,
        phone: profile.phone,
      ),
      children: [
        _StatsRow(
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
        _EditButton(
          onPressed: () => context.push(
            RoutePaths.profileEdit,
            extra: (profile, null),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Section(
          icon: Icons.person_rounded,
          title: 'Hesabım',
          children: [
            _MenuRow(
              title: 'Taleplerim',
              trailing: stats.activeJobs > 0
                  ? _Badge.orange('${stats.activeJobs} Aktif')
                  : null,
              onTap: () => context.push(RoutePaths.taleplerim),
            ),
            const _Divider(),
            _MenuRow(
              title: 'Ödemelerim',
              onTap: () => _openPlaceholder(context, 'Ödemelerim'),
            ),
            const _Divider(),
            _MenuRow(
              title: 'Favorilerim',
              onTap: () => _openPlaceholder(context, 'Favorilerim'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _Section(
          icon: Icons.settings_rounded,
          title: 'Uygulama',
          children: [
            _MenuRow(
              title: 'Bildirim Ayarları',
              onTap: () => _openPlaceholder(context, 'Bildirim Ayarları'),
            ),
            const _Divider(),
            _MenuRow(
              title: 'Sözleşmeler',
              onTap: () => _openPlaceholder(context, 'Sözleşmeler'),
            ),
            const _Divider(),
            _MenuRow(
              title: 'Yardım & Destek',
              onTap: () => _openPlaceholder(context, 'Yardım & Destek'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        _LogoutButton(onTap: onLogout),
      ],
    );
  }
}

// ─── CUSTOMER HERO ────────────────────────────────────

class _CustomerHero extends StatelessWidget {
  const _CustomerHero({
    required this.initials,
    required this.name,
    required this.phone,
  });
  final String initials;
  final String name;
  final String phone;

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
                  child: CircleAvatar(
                    radius: avatarSize / 2,
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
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
                    _Pill.white('BİREYSEL'),
                    _Pill.green('Doğrulanmış'),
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

// ═══════════════════════════════════════════════════════
// CORPORATE BODY
// ═══════════════════════════════════════════════════════

class _CorporateBody extends StatelessWidget {
  const _CorporateBody({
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
    final address = _joinLines([
      corporateProfile?.address ?? profile.address,
      _joinParts([
        corporateProfile?.district ?? profile.district,
        corporateProfile?.city ?? profile.city,
      ]),
    ]);

    return _ProfileShell(
      hero: _CorporateHero(
        name: companyName,
        phone: profile.phone,
        sector: sector,
        isVerified: corporateProfile?.isVerified ?? false,
      ),
      children: [
        _StatsRow(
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
        _EditButton(
          onPressed: () => context.push(
            RoutePaths.profileEdit,
            extra: (profile, corporateProfile),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Section(
          icon: Icons.business_rounded,
          title: 'İşletme Bilgileri',
          children: [
            const _InfoRow(label: 'Adres'),
            const SizedBox(height: AppSpacing.xxs),
            _Sub(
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
            const _InfoRow(label: 'Vergi Bilgileri'),
            const SizedBox(height: AppSpacing.sm),
            _DocRow(
              icon: Icons.receipt_long_rounded,
              title:
                  corporateProfile?.taxOffice ?? 'Vergi dairesi belirtilmemiş',
              subtitle:
                  corporateProfile?.taxNumber ?? 'Vergi numarası belirtilmemiş',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _Section(
          icon: Icons.admin_panel_settings_rounded,
          title: 'Yönetim',
          children: [
            _MenuRow(
              title: 'Taleplerim',
              trailing: stats.activeJobs > 0
                  ? _Badge.orange('${stats.activeJobs} Aktif')
                  : null,
              onTap: () => context.push(RoutePaths.taleplerim),
            ),
            const _Divider(),
            _MenuRow(
              title: 'Ödemelerim',
              onTap: () => _openPlaceholder(context, 'Ödemelerim'),
            ),
            const _Divider(),
            _MenuRow(
              title: 'İş Ortaklarım',
              onTap: () => _openPlaceholder(context, 'İş Ortaklarım'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _Section(
          icon: Icons.support_rounded,
          title: 'Destek',
          children: [
            _MenuRow(
              title: 'Yardım Merkezi',
              onTap: () => _openPlaceholder(context, 'Yardım Merkezi'),
            ),
            const _Divider(),
            _MenuRow(
              title: 'Sözleşmeler',
              onTap: () => _openPlaceholder(context, 'Sözleşmeler'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        _LogoutButton(onTap: onLogout),
      ],
    );
  }
}

// ─── CORPORATE HERO ───────────────────────────────────

class _CorporateHero extends StatelessWidget {
  const _CorporateHero({
    required this.name,
    required this.phone,
    required this.isVerified,
    this.sector,
  });
  final String name;
  final String phone;
  final String? sector;
  final bool isVerified;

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
                  child: Icon(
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
                    const _Pill.white('KURUMSAL'),
                    if (isVerified) const _Pill.green('Doğrulanmış İşletme'),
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

class _DocRow extends StatelessWidget {
  const _DocRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final indent = _indent(context);
    return Padding(
      padding: EdgeInsets.only(left: indent, right: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: AppColors.textSecondary, size: 18),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
// PROVIDER BODY
// ═══════════════════════════════════════════════════════

class _ProviderBody extends StatefulWidget {
  const _ProviderBody({
    required this.profile,
    required this.pp,
    required this.onLogout,
    this.categoryName,
    this.paymentDetails,
    this.documents = const <ProviderDocument>[],
    this.portfolioImageUrls = const <String>[],
    this.onAvailabilityChanged,
  });
  final Profile profile;
  final ProviderProfile? pp;
  final String? categoryName;
  final ProviderPaymentDetails? paymentDetails;
  final List<ProviderDocument> documents;
  final List<String> portfolioImageUrls;
  final Future<bool> Function(bool value)? onAvailabilityChanged;
  final VoidCallback onLogout;

  @override
  State<_ProviderBody> createState() => _ProviderBodyState();
}

class _ProviderBodyState extends State<_ProviderBody> {
  late bool _available;

  @override
  void initState() {
    super.initState();
    _available = widget.pp?.isAvailable ?? true;
  }

  @override
  void didUpdateWidget(covariant _ProviderBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pp?.isAvailable != widget.pp?.isAvailable) {
      _available = widget.pp?.isAvailable ?? true;
    }
  }

  Future<void> _setAvailability(bool value) async {
    final previous = _available;
    setState(() => _available = value);

    final didUpdate = await widget.onAvailabilityChanged?.call(value) ?? false;
    if (!didUpdate && mounted) {
      setState(() => _available = previous);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pp;
    final rating = (p?.avgRating ?? 0).toStringAsFixed(1);
    final reviews = '${p?.totalReviews ?? 0}';
    final jobs = '${p?.totalJobs ?? 0}';
    final categoryLabels = <String>[
      if (_isNotBlank(widget.categoryName)) widget.categoryName!.trim(),
      if (_isNotBlank(p?.title)) p!.title.trim(),
    ];

    return _ProfileShell(
      hero: _HeroBase(
        initials: _initials(widget.profile.fullName),
        name: widget.profile.fullName,
        pills: [
          if (p?.verificationStatus == ProviderVerificationStatus.approved)
            const _Pill.green('Doğrulanmış Usta')
          else
            _Pill.white(p?.verificationStatus.label ?? 'Başvuru yok'),
        ],
      ),
      children: [
        _StatsRow(
          items: const [
            (Icons.star_rounded, '', 'Puan', AppColors.warning),
            (Icons.work_rounded, '', 'İş', AppColors.primary),
            (Icons.reviews_rounded, '', 'Yorum', AppColors.tertiary),
          ],
          values: [rating, jobs, reviews],
        ),
        const SizedBox(height: AppSpacing.lg),
        _AvailabilityCard(
          available: _available,
          onChanged: widget.onAvailabilityChanged == null
              ? null
              : (value) => _setAvailability(value),
        ),
        const SizedBox(height: AppSpacing.lg),
        _EditButton(
          onPressed: () => context.push(
            RoutePaths.profileEdit,
            extra: (widget.profile, null),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Section(
          icon: Icons.business_rounded,
          title: 'İşletme & Yetkinlik',
          children: [
            const _InfoRow(label: 'Kategoriler'),
            const SizedBox(height: AppSpacing.sm),
            _Sub(
              child: categoryLabels.isEmpty
                  ? const Text(
                      'Kategori belirtilmemiş',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: categoryLabels
                          .map((c) => _Chip(label: c))
                          .toList(),
                    ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _InfoRow(label: 'Hizmet Bölgesi'),
            const SizedBox(height: AppSpacing.xxs),
            _Sub(
              child: Text(
                widget.profile.district != null && widget.profile.city != null
                    ? '${widget.profile.district}, ${widget.profile.city}'
                    : 'Konum belirtilmemiş',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _Sub(
              child: Row(
                children: [
                  const Icon(
                    Icons.near_me_rounded,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    p?.emergencyService ?? false
                        ? 'Acil Servis Yarıçapı: ${(p?.emergencyRadiusKm ?? 5).toStringAsFixed(0)} km'
                        : 'Acil servis kapalı',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _Section(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Finansal Bilgiler',
          children: [
            _InfoRow(
              label: 'Alt Üye İşyeri',
              trailing: p?.isVerified ?? false
                  ? const _Badge.green('Onaylı')
                  : const _Badge.orange('İncelemede'),
            ),
            const _Divider(),
            _InfoRow(
              label: 'IBAN',
              trailing: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: Text(
                  _maskIban(widget.paymentDetails?.iban),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _Section(
          icon: Icons.folder_rounded,
          title: 'Belgeler & Portfolyo',
          children: [
            _InfoRow(
              label: 'Belge Durumu',
              trailing: _documentsBadge(widget.documents),
            ),
            const _Divider(),
            if (widget.documents.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  'Henüz belge yüklenmemiş.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              ...widget.documents.take(3).expand((document) sync* {
                yield _DocRow(
                  icon: Icons.article_rounded,
                  title: document.title ?? document.documentType ?? 'Belge',
                  subtitle: document.status.label,
                );
                yield const _Divider();
              }),
            const _InfoRow(label: 'Çalışma Galerisi'),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: List.generate(
                  3,
                  (i) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: i < 2 ? AppSpacing.xs : 0,
                      ),
                      child: _PortfolioThumb(
                        imageUrl: i < widget.portfolioImageUrls.length
                            ? widget.portfolioImageUrls[i]
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        _LogoutButton(onTap: widget.onLogout),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════
// PROFILE SHELL (scroll + bottom padding for nav)
// ═══════════════════════════════════════════════════════

class _ProfileShell extends StatelessWidget {
  const _ProfileShell({required this.hero, required this.children});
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

class _HeroBase extends StatelessWidget {
  const _HeroBase({
    required this.initials,
    required this.name,
    required this.pills,
  });

  final String initials;
  final String name;
  final List<Widget> pills;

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
                  child: CircleAvatar(
                    radius: avatarSize / 2,
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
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

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({required this.available, required this.onChanged});
  final bool available;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final color = available ? AppColors.tertiary : AppColors.textMuted;
    final hPad = _padCardH(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: hPad,
          vertical: AppSpacing.md + 2,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: available
                ? AppColors.tertiary.withValues(alpha: 0.2)
                : AppColors.border.withValues(alpha: 0.4),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              available ? Icons.toggle_on_rounded : Icons.toggle_off_rounded,
              color: color,
              size: 22,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hizmet Durumu',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    available ? 'Taleplere açıksınız' : 'Taleplere kapalısınız',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            Switch.adaptive(
              value: available,
              activeTrackColor: AppColors.tertiary,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
// STATS
// ═══════════════════════════════════════════════════════

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.items, this.values});
  final List<(IconData, String, String, Color)> items;
  final List<String>? values;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 380;
        final gap = wide ? AppSpacing.sm : AppSpacing.xs;
        final hPad = wide ? AppSpacing.lg : AppSpacing.md;
        final children = <Widget>[];
        for (var i = 0; i < items.length; i++) {
          if (i > 0) children.add(SizedBox(width: gap));
          children.add(
            Expanded(
              child: _StatCard(
                icon: items[i].$1,
                value: values != null ? values![i] : items[i].$2,
                label: items[i].$3,
                color: items[i].$4,
              ),
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: Row(children: children),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tiny = constraints.maxWidth < 100;
        final iconSize = tiny ? 18.0 : 22.0;
        final valSize = tiny ? 15.0 : 18.0;
        final labelSize = tiny ? 10.0 : 11.0;
        return Container(
          padding: EdgeInsets.symmetric(
            vertical: tiny ? AppSpacing.sm : AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: iconSize),
              const SizedBox(height: AppSpacing.sm),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: valSize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: labelSize,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                  height: 1.2,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PortfolioThumb extends StatelessWidget {
  const _PortfolioThumb({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        height: 88,
        color: AppColors.surfaceVariant,
        child: _isNotBlank(imageUrl)
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(
                    Icons.broken_image_rounded,
                    color: AppColors.textMuted,
                    size: 24,
                  ),
                ),
              )
            : const Center(
                child: Icon(
                  Icons.image_rounded,
                  color: AppColors.textMuted,
                  size: 24,
                ),
              ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
// SECTION CARD
// ═══════════════════════════════════════════════════════

class _Section extends StatelessWidget {
  const _Section({this.icon, required this.title, required this.children});
  final IconData? icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final hPad = constraints.maxWidth > 400 ? AppSpacing.lg : AppSpacing.md;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 2, bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 15, color: AppColors.textSecondary),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        color: AppColors.text,
                        letterSpacing: 0.3,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: children,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════
// MENU & INFO ROWS
// ═══════════════════════════════════════════════════════

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.title, this.trailing, this.onTap});
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hPad = _padH(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: hPad,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                    height: 1.35,
                  ),
                ),
              ),
              if (trailing != null)
                Flexible(child: trailing!)
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0x20000000),
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, this.trailing});
  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.3,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
// ATOMS: Chip, Badge, Pill, Divider, Logout
// ═══════════════════════════════════════════════════════

class _Chip extends StatelessWidget {
  const _Chip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge.orange(this.text) : _color = AppColors.secondary;
  const _Badge.green(this.text) : _color = AppColors.tertiary;
  final String text;
  final Color _color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: _color,
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill.white(this.text)
    : bgColor = const Color(0x1AFFFFFF),
      textColor = const Color(0xE6FFFFFF),
      icon = null;
  const _Pill.green(this.text)
    : bgColor = const Color(0xFF1A3D2A),
      textColor = const Color(0xFF7DE3A4),
      icon = Icons.verified_rounded;

  final String text;
  final Color bgColor;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: AppSpacing.lg),
      child: Divider(height: 1),
    );
  }
}

class _EditButton extends StatelessWidget {
  const _EditButton({this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hPad = constraints.maxWidth > 400 ? AppSpacing.lg : AppSpacing.md;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton.tonalIcon(
              onPressed: onPressed,
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text('Profili Düzenle'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                foregroundColor: AppColors.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                textStyle: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(height: 1.2),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LogoutButton extends ConsumerWidget {
  const _LogoutButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final isLoading = auth.isSigningOut;
    final hPad = _padH(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Material(
          color: AppColors.error.withValues(alpha: 0.03),
          child: InkWell(
            onTap: isLoading ? null : onTap,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.12),
                ),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isLoading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.error,
                      ),
                    )
                  else ...[
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.error,
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Çıkış Yap',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.error,
                        height: 1.2,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
// SKELETON & ERROR
// ═══════════════════════════════════════════════════════

class _Skeleton extends StatefulWidget {
  const _Skeleton();
  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);
  late final _anim = Tween<double>(
    begin: -2,
    end: 2,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) => ListView(
        padding: EdgeInsets.only(top: top),
        children: [
          _block(260),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: List.generate(
                3,
                (_) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _block(76),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: _block(180),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: _block(180),
          ),
        ],
      ),
    );
  }

  Widget _block(double h) {
    return Container(
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: LinearGradient(
          colors: const [
            Color(0xFFECEEF1),
            Color(0xFFDFE3E8),
            Color(0xFFECEEF1),
          ],
          stops: [_anim.value + 2, _anim.value + 3, _anim.value + 4],
        ),
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              size: 32,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Profil bilgileri yüklenemedi.',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          const Text(
            'Lütfen daha sonra tekrar deneyin.',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── RESPONSIVE SUB-CONTENT WRAPPER ─────────────────

class _Sub extends StatelessWidget {
  const _Sub({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: _indent(context)),
      child: child,
    );
  }
}

// ─── HELPERS ──────────────────────────────────────────

String _initials(String fullName) {
  final parts = fullName.trim().split(' ');
  if (parts.isEmpty) return '?';
  final first = parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '';
  final last = parts.length > 1 && parts.last.isNotEmpty
      ? parts.last[0].toUpperCase()
      : '';
  return '$first$last';
}

bool _isNotBlank(String? value) {
  return value != null && value.trim().isNotEmpty;
}

String _joinParts(List<String?> parts) {
  return parts.where(_isNotBlank).map((part) => part!.trim()).join(', ');
}

String _joinLines(List<String?> lines) {
  return lines.where(_isNotBlank).map((line) => line!.trim()).join('\n');
}

String _maskIban(String? iban) {
  if (!_isNotBlank(iban)) return 'IBAN belirtilmemiş';

  final normalized = iban!.replaceAll(' ', '');
  if (normalized.length <= 8) return normalized;

  final prefix = normalized.substring(0, 4);
  final suffix = normalized.substring(normalized.length - 4);
  return '$prefix **** **** **** $suffix';
}

Widget _documentsBadge(List<ProviderDocument> documents) {
  if (documents.isEmpty) return const _Badge.orange('Eksik');

  final approvedCount = documents
      .where((document) => document.status == ProviderDocumentStatus.approved)
      .length;
  if (approvedCount == documents.length) {
    return const _Badge.green('Onaylı');
  }
  return _Badge.orange('$approvedCount/${documents.length} Onaylı');
}
