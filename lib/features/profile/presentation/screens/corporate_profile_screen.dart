import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../domain/profile.dart';
import '../controllers/profile_view_providers.dart';

class CorporateProfileScreen extends ConsumerWidget {
  const CorporateProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final userId = authState.session?.user.id;

    if (userId == null) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(context),
        body: const _SkeletonLoader(),
      );
    }

    final profileAsync = ref.watch(profileViewProvider(userId));

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context),
      body: profileAsync.when(
        loading: () => const _SkeletonLoader(),
        error: (_, _) => const _ErrorBody(),
        data: (state) {
          final profile = state.profile;
          if (profile == null) return const _ErrorBody();
          return _Body(profile: profile, onSignOut: () => _handleSignOut(context, ref));
        },
      ),
    );
  }

  static PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
        ),
        onPressed: () => context.canPop() ? context.pop() : null,
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: IconButton(
            icon: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const Icon(Icons.business_rounded, color: Colors.white, size: 20),
            ),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
    final router = GoRouter.of(context);
    await ref.read(authControllerProvider.notifier).signOut();
    if (context.mounted) router.go(RoutePaths.welcome);
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.profile, required this.onSignOut});
  final Profile profile;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _CorpHero(companyName: profile.fullName),
        const SizedBox(height: AppSpacing.lg),
        // Stats
        const _StatsRow(),
        const SizedBox(height: AppSpacing.lg),
        // Isletme Bilgileri
        _SectionCard(title: 'İşletme Bilgileri', children: [
          _InfoRow(icon: Icons.location_on_rounded, label: 'Adres'),
          const SizedBox(height: AppSpacing.xs),
          const Padding(
            padding: EdgeInsets.only(left: 64, right: AppSpacing.md),
            child: Text('Sanayi Mah. Teknoloji Cad. No:42\nKadıköy, İstanbul', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.text, height: 1.5)),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Map card with overlay button
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Container(
              height: 130,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Stack(
                children: [
                  const Center(child: Icon(Icons.map_rounded, color: AppColors.textMuted, size: 40)),
                  Positioned(
                    right: AppSpacing.sm, bottom: AppSpacing.sm,
                    child: SizedBox(
                      height: 36,
                      child: FilledButton.tonalIcon(
                        onPressed: () {},
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: const Text('Haritada Gör', style: TextStyle(fontSize: 12)),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _Divider(),
          const SizedBox(height: AppSpacing.sm),
          _InfoRow(icon: Icons.folder_rounded, label: 'Belgelerim'),
          const SizedBox(height: AppSpacing.sm),
          _DocTile(icon: Icons.article_rounded, title: 'Vergi Levhası', meta: 'PDF • 2.4 MB', color: AppColors.error),
          const _Divider(),
          _DocTile(icon: Icons.article_rounded, title: 'Ticaret Sicil Gazetesi', meta: 'PDF • 1.8 MB', color: AppColors.primary),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(width: double.infinity, child: TextButton(onPressed: () {}, child: const Text('Tümünü Görüntüle', style: TextStyle(fontWeight: FontWeight.w600)))),
        ]),
        const SizedBox(height: AppSpacing.md),
        // Yonetim
        _SectionCard(title: 'Yönetim', children: [
          _MenuItem(icon: Icons.work_outline_rounded, title: 'Taleplerim', trailing: const _Badge.orange('5 Aktif')),
          const _Divider(),
          _MenuItem(icon: Icons.payment_rounded, title: 'Ödemelerim'),
          const _Divider(),
          _MenuItem(icon: Icons.handshake_rounded, title: 'İş Ortaklarım'),
        ]),
        const SizedBox(height: AppSpacing.md),
        // Destek
        _SectionCard(title: 'Destek', children: [
          _MenuItem(icon: Icons.support_rounded, title: 'Yardım Merkezi'),
          const _Divider(),
          _MenuItem(icon: Icons.description_outlined, title: 'Sözleşmeler'),
          const _Divider(),
          _MenuItem(icon: Icons.logout_rounded, title: 'Çıkış Yap', destructive: true, onTap: onSignOut),
        ]),
        const SizedBox(height: AppSpacing.xl),
        // CTA
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.edit_rounded, size: 20),
              label: const Text('İşletme Bilgilerini Düzenle'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md))),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Material(
              color: AppColors.error.withValues(alpha: 0.04),
              child: InkWell(
                onTap: onSignOut,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.15)),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: const Icon(Icons.logout_rounded, color: AppColors.error, size: 18),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Text(
                        'Çıkış Yap',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.error),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}

// ─── CORPORATE HERO ───────────────────────────────────

class _CorpHero extends StatelessWidget {
  const _CorpHero({required this.companyName});
  final String companyName;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 480,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, Color(0xFF162942), Color(0xFF1A2F4A)],
            ),
          ),
        ),
        Positioned(top: -30, right: -70, child: Container(width: 180, height: 180, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.surface.withValues(alpha: 0.04)))),
        Positioned(bottom: 80, left: -60, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.secondary.withValues(alpha: 0.06)))),
        Padding(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
            child: Column(
              children: [
                // Company logo
                Container(
                  width: 88, height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.surface.withValues(alpha: 0.2), width: 2),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 30, offset: const Offset(0, 12))],
                  ),
                  child: const Icon(Icons.business_rounded, color: AppColors.surface, size: 42),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(companyName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.surface, letterSpacing: -0.3)),
                const SizedBox(height: AppSpacing.xxs),
                const Text('Metal İşleme ve Üretim', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF8A97B0))),
                const SizedBox(height: AppSpacing.sm),
                const _Pill(text: 'Doğrulanmış İşletme', bgColor: Color(0xFF1A3D2A), textColor: Color(0xFF7DE3A4), icon: Icons.verified_rounded),
                const SizedBox(height: AppSpacing.xl),
                // Glassmorphism info card
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppColors.surface.withValues(alpha: 0.1)),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 300;
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _HeroInfo(icon: Icons.description_rounded, label: 'Vergi No', value: '123 456 7890', compact: compact),
                              _HeroInfo(icon: Icons.person_rounded, label: 'Yetkili', value: 'Mehmet Kaya', compact: compact),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroInfo extends StatelessWidget {
  const _HeroInfo({required this.icon, required this.label, required this.value, required this.compact});
  final IconData icon;
  final String label;
  final String value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: compact ? 32 : 40, height: compact ? 32 : 40,
          decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppRadius.sm)),
          child: Icon(icon, size: compact ? 16 : 20, color: const Color(0xFFB5C1D4)),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(value, style: TextStyle(fontSize: compact ? 14 : 16, fontWeight: FontWeight.w700, color: AppColors.surface)),
        Text(label, style: TextStyle(fontSize: compact ? 10 : 11, fontWeight: FontWeight.w500, color: const Color(0xFF8A97B0))),
      ],
    );
  }
}

// ─── STATS ROW ────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 400;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: wide ? AppSpacing.lg : AppSpacing.md),
          child: Row(
            children: [
              Expanded(child: _StatCard(icon: Icons.receipt_long_rounded, value: '24', label: 'Talepler', color: AppColors.primary)),
              SizedBox(width: wide ? AppSpacing.sm : AppSpacing.xs),
              Expanded(child: _StatCard(icon: Icons.check_circle_rounded, value: '18', label: 'Tamamlanan', color: AppColors.tertiary)),
              SizedBox(width: wide ? AppSpacing.sm : AppSpacing.xs),
              Expanded(child: _StatCard(icon: Icons.handshake_rounded, value: '5', label: 'Ortak', color: AppColors.warning)),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.value, required this.label, required this.color});
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text))),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

// ─── SECTION CARD ─────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xxs + 2, bottom: AppSpacing.sm),
            child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.8)),
          ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
              boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ),
        ],
      ),
    );
  }
}

// ─── MENU ITEM ────────────────────────────────────────

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.title, this.trailing, this.destructive = false, this.onTap});
  final IconData icon;
  final String title;
  final Widget? trailing;
  final bool destructive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.textSecondary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs, vertical: AppSpacing.sm + 2),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: destructive ? AppColors.error.withValues(alpha: 0.08) : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: destructive ? AppColors.error : AppColors.text))),
              if (trailing != null) trailing! else const Icon(Icons.chevron_right_rounded, color: Color(0x260C1C33), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── DOC TILE ─────────────────────────────────────────

class _DocTile extends StatelessWidget {
  const _DocTile({required this.icon, required this.title, required this.meta, required this.color});
  final IconData icon;
  final String title;
  final String meta;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 64, right: AppSpacing.md),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppRadius.sm)),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text)),
                    Text(meta, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textMuted)),
                  ]),
                ),
                const Icon(Icons.download_rounded, color: AppColors.textMuted, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── SHARED SMALL WIDGETS ─────────────────────────────

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.sm)), child: Icon(icon, color: AppColors.textSecondary, size: 20)),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text))),
    ]);
  }
}

class _Badge extends StatelessWidget {
  const _Badge.orange(this.text) : _color = AppColors.secondary;
  final String text;
  final Color _color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xxs + 2),
    decoration: BoxDecoration(color: _color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.pill)),
    child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _color)),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.bgColor, required this.textColor, this.icon});
  final String text;
  final Color bgColor;
  final Color textColor;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xxs + 2),
    decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(AppRadius.pill)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 13, color: textColor), const SizedBox(width: 4)],
      Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textColor)),
    ]),
  );
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => const Padding(padding: EdgeInsets.only(left: 64), child: Divider(height: 1));
}

// ─── SKELETON ─────────────────────────────────────────

class _SkeletonLoader extends StatefulWidget {
  const _SkeletonLoader();
  @override
  State<_SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<_SkeletonLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
    ..repeat(reverse: true);
  late final Animation<double> _anim = Tween<double>(begin: -2, end: 2).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final topPad = MediaQuery.of(context).padding.top + kToolbarHeight;
        return ListView(
          padding: EdgeInsets.only(top: topPad),
          children: [
            _shim(280),
          const SizedBox(height: AppSpacing.lg),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: Row(children: List.generate(3, (i) => Expanded(child: Padding(padding: EdgeInsets.symmetric(horizontal: i == 1 ? AppSpacing.xxs : 0), child: _shim(80)))))),
          const SizedBox(height: AppSpacing.lg),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: _shim(220)),
          const SizedBox(height: AppSpacing.md),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: _shim(160)),
          const SizedBox(height: AppSpacing.md),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: _shim(120)),
        ],
      );
    },
  );
}

  Widget _shim(double h) => Container(
    height: h,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      gradient: LinearGradient(
        colors: const [Color(0xFFECEEF1), Color(0xFFDFE3E8), Color(0xFFECEEF1)],
        stops: [_anim.value + 2, _anim.value + 3, _anim.value + 4],
      ),
    ),
  );
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody();
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 72, height: 72, decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.xl)), child: const Icon(Icons.error_outline_rounded, size: 32, color: AppColors.textMuted)),
      const SizedBox(height: AppSpacing.lg),
      const Text('Profil bilgileri yüklenemedi.', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
      const SizedBox(height: AppSpacing.xxs),
      const Text('Lütfen daha sonra tekrar deneyin.', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.textMuted)),
    ]),
  );
}
