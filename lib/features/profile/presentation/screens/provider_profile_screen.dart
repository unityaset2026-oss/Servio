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
import '../../domain/provider_profile.dart';
import '../controllers/profile_view_providers.dart';

class ProviderProfileScreen extends ConsumerWidget {
  const ProviderProfileScreen({super.key});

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
          return _Body(
            profile: profile,
            providerProfile: state.providerProfile,
            onSignOut: () => _handleSignOut(context, ref),
          );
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
              child: const Icon(Icons.edit_rounded, color: Colors.white, size: 20),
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

class _Body extends StatefulWidget {
  const _Body({required this.profile, required this.providerProfile, required this.onSignOut});
  final Profile profile;
  final ProviderProfile? providerProfile;
  final VoidCallback onSignOut;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  bool _isAvailable = true;
  static const _categories = ['Kombi Bakımı', 'Tesisat', 'Elektrik'];

  @override
  Widget build(BuildContext context) {
    final fullName = widget.profile.fullName;
    final initials = _initials(fullName);
    final provider = widget.providerProfile;
    final rating = (provider?.avgRating ?? 0).toStringAsFixed(1);
    final reviews = provider?.totalReviews ?? 0;
    final jobs = provider?.totalJobs ?? 0;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _ProviderHero(initials: initials, fullName: fullName, rating: rating, reviews: reviews, provider: provider),
        const SizedBox(height: AppSpacing.lg),
        // Stats
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              _StatCard(icon: Icons.star_rounded, value: rating, label: 'Puan', color: AppColors.warning),
              const SizedBox(width: AppSpacing.sm),
              _StatCard(icon: Icons.work_rounded, value: '$jobs', label: 'İş', color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              _StatCard(icon: Icons.reviews_rounded, value: '$reviews', label: 'Yorum', color: AppColors.tertiary),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Availability Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: _isAvailable ? AppColors.tertiary.withValues(alpha: 0.25) : AppColors.border.withValues(alpha: 0.4)),
              boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 340;
                return Row(
                  children: [
                    Container(
                      width: compact ? 36 : 44, height: compact ? 36 : 44,
                      decoration: BoxDecoration(
                        color: _isAvailable ? AppColors.tertiary.withValues(alpha: 0.1) : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Icon(
                        _isAvailable ? Icons.toggle_on_rounded : Icons.toggle_off_rounded,
                        color: _isAvailable ? AppColors.tertiary : AppColors.textMuted,
                        size: compact ? 22 : 26,
                      ),
                    ),
                    SizedBox(width: compact ? AppSpacing.sm : AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hizmet Durumu', style: TextStyle(fontSize: compact ? 13 : 15, fontWeight: FontWeight.w600, color: AppColors.text)),
                          const SizedBox(height: 2),
                          Text(
                            _isAvailable ? 'Taleplere açıksınız' : 'Taleplere kapalısınız',
                            style: TextStyle(fontSize: compact ? 11 : 12, fontWeight: FontWeight.w500, color: _isAvailable ? AppColors.tertiary : AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _isAvailable,
                      activeTrackColor: AppColors.tertiary,
                      onChanged: (v) => setState(() => _isAvailable = v),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Isletme & Yetkinlik
        _SectionCard(title: 'İşletme & Yetkinlik', children: [
          _InfoRow(icon: Icons.category_rounded, label: 'Kategoriler'),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(left: 64, right: AppSpacing.md),
            child: Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: _categories.map((c) => _Chip(label: c)).toList()),
          ),
          const SizedBox(height: AppSpacing.lg),
          _InfoRow(icon: Icons.location_on_rounded, label: 'Hizmet Bölgesi'),
          const SizedBox(height: AppSpacing.xxs),
          Padding(
            padding: const EdgeInsets.only(left: 64),
            child: Text(
              widget.profile.district != null && widget.profile.city != null ? '${widget.profile.district}, ${widget.profile.city}' : 'Konum belirtilmemiş',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.text),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Padding(
            padding: EdgeInsets.only(left: 64),
            child: Row(
              children: [
                Icon(Icons.near_me_rounded, size: 14, color: AppColors.textMuted),
                SizedBox(width: AppSpacing.xxs),
                Text('Acil Servis Yarıçapı: 5 km', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ]),
        const SizedBox(height: AppSpacing.md),

        // Finansal Bilgiler
        _SectionCard(title: 'Finansal Bilgiler', children: [
          _InfoRow(icon: Icons.account_balance_rounded, label: 'Alt Üye İşyeri', trailing: const _Badge.green('Onaylı')),
          const _Divider(),
          _InfoRow(
            icon: Icons.credit_card_rounded,
            label: 'IBAN',
            trailing: const Padding(
              padding: EdgeInsets.only(right: AppSpacing.md),
              child: Text('TR12 **** **** **** 3456 78', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
            ),
          ),
        ]),
        const SizedBox(height: AppSpacing.md),

        // Belgeler & Portfolyo
        _SectionCard(title: 'Belgeler & Portfolyo', children: [
          _InfoRow(icon: Icons.verified_user_rounded, label: 'Belge Durumu', trailing: const _Badge.green('Onaylı')),
          const _Divider(),
          const _SubLabel('ÇALIŞMA GALERİSİ'),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: List.generate(3, (i) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < 2 ? AppSpacing.xs : 0),
                  child: Container(
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Center(child: Icon(Icons.image_rounded, color: AppColors.textMuted, size: 28)),
                  ),
                ),
              )),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ]),
        const SizedBox(height: AppSpacing.xl),

        // Bullet CTA button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.edit_rounded, size: 20),
              label: const Text('Profili Düzenle'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
              ),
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
                onTap: widget.onSignOut,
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

// ─── PROVIDER HERO ────────────────────────────────────

class _ProviderHero extends StatelessWidget {
  const _ProviderHero({required this.initials, required this.fullName, required this.rating, required this.reviews, this.provider});
  final String initials;
  final String fullName;
  final String rating;
  final int reviews;
  final ProviderProfile? provider;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 400,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, Color(0xFF162942), Color(0xFF1A2F4A)],
            ),
          ),
        ),
        Positioned(
          top: -40, right: -60,
          child: Container(width: 200, height: 200, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.surface.withValues(alpha: 0.04))),
        ),
        Positioned(
          bottom: 60, left: -50,
          child: Container(width: 140, height: 140, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.secondary.withValues(alpha: 0.06))),
        ),
        Padding(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
            child: Column(
              children: [
                Container(
                  width: 96, height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface.withValues(alpha: 0.25), width: 3),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 30, offset: const Offset(0, 12)),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.surface.withValues(alpha: 0.12),
                    child: Text(initials, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.surface)),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(fullName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.surface, letterSpacing: -0.3)),
                const SizedBox(height: AppSpacing.xxs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star_rounded, size: 18, color: AppColors.warning),
                    const SizedBox(width: 4),
                    Text('$rating • $reviews Yorum', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFFB5C1D4))),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                const _Pill(text: 'Doğrulanmış Usta', bgColor: Color(0xFF1A3D2A), textColor: Color(0xFF7DE3A4), icon: Icons.verified_rounded),
                const SizedBox(height: AppSpacing.xl),
                // Glasmorphism stats card in hero
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppColors.surface.withValues(alpha: 0.1)),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 300;
                          final count = compact ? 0 : (provider?.totalJobs ?? 0);
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _HeroStat(value: rating, label: 'Puan', compact: compact),
                              _HeroStat(value: '$reviews', label: 'Yorum', compact: compact),
                              _HeroStat(value: '$count', label: 'İş', compact: compact),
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

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label, required this.compact});
  final String value;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.surface)),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF8A97B0))),
      ],
    );
  }
}

// ─── SHARED WIDGETS ───────────────────────────────────

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.value, required this.label, required this.color});
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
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
      ),
    );
  }
}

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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, this.trailing});
  final IconData icon;
  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.sm)),
          child: Icon(icon, color: AppColors.textSecondary, size: 20),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text))),
        ?trailing,
      ],
    );
  }
}

class _SubLabel extends StatelessWidget {
  const _SubLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 64),
    child: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.6)),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xxs + 2),
      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge.green(this.text) : _color = AppColors.tertiary;
  final String text;
  final Color _color;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs + 1),
      decoration: BoxDecoration(color: _color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _color)),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.bgColor, required this.textColor, this.icon});
  final String text;
  final Color bgColor;
  final Color textColor;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xxs + 2),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: textColor), const SizedBox(width: 4)],
        Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textColor)),
      ]),
    );
  }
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
            _shim(260),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(children: List.generate(3, (i) => Expanded(child: Padding(padding: EdgeInsets.symmetric(horizontal: i == 1 ? AppSpacing.xxs : 0), child: _shim(80))))),
          ),
          const SizedBox(height: AppSpacing.lg),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: _shim(180)),
          const SizedBox(height: AppSpacing.md),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: _shim(160)),
          const SizedBox(height: AppSpacing.md),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: _shim(200)),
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

String _initials(String fullName) {
  final parts = fullName.trim().split(' ');
  if (parts.isEmpty) return '?';
  final first = parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '';
  final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0].toUpperCase() : '';
  return '$first$last';
}
