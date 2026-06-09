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

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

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
        error: (_, _) => const _ProfileErrorBody(),
        data: (state) {
          final profile = state.profile;
          if (profile == null) return const _ProfileErrorBody();
          return _ProfileBody(
            profile: profile,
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
              child: const Icon(Icons.settings_rounded, color: Colors.white, size: 20),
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

// ─── BODY ─────────────────────────────────────────────

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.profile, required this.onSignOut});
  final Profile profile;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final fullName = profile.fullName;
    final phone = profile.phone;
    final initials = _initials(fullName);
    final isWide = MediaQuery.of(context).size.width >= 480;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _HeroHeader(initials: initials, fullName: fullName, phone: phone),
        const SizedBox(height: AppSpacing.lg),
        _StatsRow(isCompact: !isWide),
        const SizedBox(height: AppSpacing.lg),
        _SectionCard(
          title: 'Hesabım',
          children: [
            _MenuItem(icon: Icons.work_outline_rounded, title: 'Taleplerim', trailing: const _Badge.orange('2 Aktif')),
            const _Divider(),
            _MenuItem(icon: Icons.payment_rounded, title: 'Ödemelerim'),
            const _Divider(),
            _MenuItem(icon: Icons.favorite_border_rounded, title: 'Favorilerim'),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _SectionCard(
          title: 'Uygulama',
          children: [
            _MenuItem(icon: Icons.notifications_outlined, title: 'Bildirim Ayarları'),
            const _Divider(),
            _MenuItem(icon: Icons.description_outlined, title: 'Sözleşmeler'),
            const _Divider(),
            _MenuItem(icon: Icons.support_rounded, title: 'Yardım & Destek'),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        // Logout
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

// ─── HERO HEADER ──────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.initials, required this.fullName, required this.phone});
  final String initials;
  final String fullName;
  final String phone;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Gradient base
        Container(
          height: 440,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, Color(0xFF162942), Color(0xFF1A2F4A)],
            ),
          ),
        ),
        // Decorative circles
        Positioned(
          top: -60, right: -80,
          child: Container(
            width: 220, height: 220,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.surface.withValues(alpha: 0.04)),
          ),
        ),
        Positioned(
          bottom: 40, left: -40,
          child: Container(
            width: 160, height: 160,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.secondary.withValues(alpha: 0.06)),
          ),
        ),
        // Content
        Padding(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
            child: Column(
              children: [
                // Avatar
                Container(
                  width: 96, height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface.withValues(alpha: 0.25), width: 3),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 30, offset: const Offset(0, 12)),
                      BoxShadow(color: AppColors.surface.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 0)),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.surface.withValues(alpha: 0.12),
                    child: Text(initials, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.surface)),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(fullName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.surface, letterSpacing: -0.3, height: 1.2)),
                const SizedBox(height: AppSpacing.sm),
                // Pills
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _Pill(text: 'BİREYSEL', bgColor: AppColors.surface.withValues(alpha: 0.12), textColor: AppColors.surface.withValues(alpha: 0.9)),
                    _Pill(text: 'Doğrulanmış', bgColor: AppColors.tertiary.withValues(alpha: 0.25), textColor: const Color(0xFF7DE3A4), icon: Icons.verified_rounded),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                // Glassmorphism contact card
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppColors.surface.withValues(alpha: 0.1)),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 360;
                          if (compact) {
                            return Column(
                              children: [
                                _ContactTile(icon: Icons.phone_rounded, text: phone),
                                const SizedBox(height: AppSpacing.sm),
                                _ContactTile(icon: Icons.email_rounded, text: 'ayse.yilmaz@email.com'),
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: _ContactTile(icon: Icons.phone_rounded, text: phone)),
                              Container(
                                width: 1, height: 32,
                                color: AppColors.surface.withValues(alpha: 0.1),
                              ),
                              Expanded(child: _ContactTile(icon: Icons.email_rounded, text: 'ayse.yilmaz@email.com')),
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

class _ContactTile extends StatelessWidget {
  const _ContactTile({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 16, color: const Color(0xFFB5C1D4)),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFFB5C1D4)),
          ),
        ),
      ],
    );
  }
}

// ─── STATS ROW ────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({this.isCompact = false});
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 400;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: wide ? AppSpacing.lg : AppSpacing.md),
          child: Row(
            children: [
              Expanded(child: _StatCard(icon: Icons.receipt_long_rounded, value: '12', label: 'Talepler', color: AppColors.primary)),
              SizedBox(width: wide ? AppSpacing.sm : AppSpacing.xs),
              Expanded(child: _StatCard(icon: Icons.check_circle_rounded, value: '8', label: 'Tamamlanan', color: AppColors.tertiary)),
              SizedBox(width: wide ? AppSpacing.sm : AppSpacing.xs),
              Expanded(child: _StatCard(icon: Icons.star_rounded, value: '4.9', label: 'Puan', color: AppColors.warning)),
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
        boxShadow: [
          BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: const Offset(0, 4)),
        ],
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
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
              boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

// ─── MENU ITEM ────────────────────────────────────────

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.title, this.trailing});
  final IconData icon;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md + 2),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppRadius.sm + 2),
            ),
            child: Icon(icon, color: AppColors.textSecondary, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.text))),
          if (trailing != null) ...[const SizedBox(width: AppSpacing.sm), trailing!] else const Icon(Icons.chevron_right_rounded, color: Color(0x260C1C33), size: 20),
        ],
      ),
    );
  }
}

// ─── BADGE / PILL / DIVIDER ───────────────────────────

class _Badge extends StatelessWidget {
  const _Badge.orange(this.text) : _color = AppColors.secondary;

  final String text;
  final Color _color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xxs + 2),
      decoration: BoxDecoration(color: _color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _color)),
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: textColor), const SizedBox(width: 4)],
          Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textColor)),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => const Padding(padding: EdgeInsets.only(left: 64), child: Divider(height: 1));
}

// ─── SKELETON LOADER ──────────────────────────────────

class _SkeletonLoader extends StatefulWidget {
  const _SkeletonLoader();

  @override
  State<_SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<_SkeletonLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final topPad = MediaQuery.of(context).padding.top + kToolbarHeight;
        return ListView(
          padding: EdgeInsets.only(top: topPad),
          children: [
            _shimmerBlock(height: 280),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: List.generate(3, (i) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: i == 1 ? AppSpacing.xxs : 0),
                    child: _shimmerBlock(height: 80),
                  ),
                )),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: _shimmerBlock(height: 200),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: _shimmerBlock(height: 200),
            ),
          ],
        );
      },
    );
  }

  Widget _shimmerBlock({required double height}) {
    final gradient = LinearGradient(
      colors: const [Color(0xFFECEEF1), Color(0xFFDFE3E8), Color(0xFFECEEF1)],
      stops: [_animation.value + 2, _animation.value + 3, _animation.value + 4],
    );
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
    );
  }
}

// ─── ERROR ────────────────────────────────────────────

class _ProfileErrorBody extends StatelessWidget {
  const _ProfileErrorBody();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.xl)),
            child: const Icon(Icons.error_outline_rounded, size: 32, color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Profil bilgileri yüklenemedi.', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
          const SizedBox(height: AppSpacing.xxs),
          const Text('Lütfen daha sonra tekrar deneyin.', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

String _initials(String fullName) {
  final parts = fullName.trim().split(' ');
  if (parts.isEmpty) return '?';
  final first = parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '';
  final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0].toUpperCase() : '';
  return '$first$last';
}
