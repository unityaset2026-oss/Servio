import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
final _selectedNavIndexProvider = StateProvider<int>((ref) => 0);

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final navIndex = ref.watch(_selectedNavIndexProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async => await Future<void>.delayed(
            const Duration(seconds: 1)),
        child: ListView(
          children: [
            _Header(theme: theme),
            _SearchBar(theme: theme),
            _EmergencyBanner(theme: theme),
            _CategoryGrid(theme: theme),
            _buildSectionTitle(theme, 'Popüler Hizmetler',
                actionLabel: 'Tümünü Gör'),
            _HighlightCards(theme: theme),
            _buildSectionTitle(theme, 'Yakınındakiler',
                actionLabel: 'Tümünü Gör'),
            _ServiceList(theme: theme),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
      bottomNavigationBar: _BottomNav(navIndex: navIndex),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title,
      {String? actionLabel}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          if (actionLabel != null)
            GestureDetector(
              onTap: () {},
              child: Text(
                actionLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// -- HEADER --
class _Header extends StatelessWidget {
  const _Header({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              const SizedBox(height: 8),
              // SERVIO logo
              Center(
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.surface,
                      letterSpacing: 2,
                    ),
                    children: [
                      TextSpan(text: 'SERV'),
                      TextSpan(
                        text: 'IO',
                        style: TextStyle(color: AppColors.secondary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 1,
                color: AppColors.surface.withValues(alpha: 0.15),
              ),
              const SizedBox(height: 20),
              // Pill + Bell + Avatar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      'Bireysel',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined,
                            size: 22),
                        color: AppColors.surface,
                        tooltip: 'Bildirimler',
                        onPressed: () {},
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                            minWidth: 44, minHeight: 44),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6E8EB),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.person_rounded,
                            size: 18, color: AppColors.text),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Greeting
              Row(
                children: [
                  Text(
                    'Merhaba,',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.surface,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Mehmet',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Location
              SizedBox(
                height: 44,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    onTap: () {},
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 14,
                            color:
                                AppColors.surface.withValues(alpha: 0.7)),
                        const SizedBox(width: 4),
                        Text(
                          'Kadıköy, İstanbul',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color:
                                AppColors.surface.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(Icons.keyboard_arrow_down_rounded,
                            size: 16,
                            color:
                                AppColors.surface.withValues(alpha: 0.7)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -- SEARCH BAR --
class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Container(
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFC5C6CE)),
            ),
            child: Row(
              children: [
                const Icon(Icons.search_rounded,
                    size: 20, color: Color(0xFF6B7280)),
                const SizedBox(width: 12),
                Text(
                  'Hizmet veya usta ara...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -- EMERGENCY BANNER --
class _EmergencyBanner extends StatelessWidget {
  const _EmergencyBanner({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
      child: Material(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () {},
          child: Container(
            constraints: const BoxConstraints(minHeight: 80),
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(Icons.bolt_rounded,
                      size: 24, color: AppColors.secondary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Acil servise mi ihtiyacın var?',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Anında en yakın ustayı çağır.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color:
                              AppColors.surface.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    size: 24, color: AppColors.surface),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -- CATEGORY GRID --
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.theme});
  final ThemeData theme;

  static const _items = [
    ('Tesisat', Icons.plumbing_rounded),
    ('Elektrik', Icons.bolt_rounded),
    ('Boyama', Icons.format_paint_rounded),
    ('Temizlik', Icons.cleaning_services_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kategoriler', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _items.map((item) {
              return Flexible(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppRadius.md),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.shadow,
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Icon(item.$2,
                              size: 24, color: AppColors.primary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.$1,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// -- HIGHLIGHT CARDS --
class _HighlightCards extends StatelessWidget {
  const _HighlightCards({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: _HighlightCard(
              theme: theme,
              title: 'Kombi Bakımı',
              subtitle: 'Tesisat',
              price: '₺750',
              badge: 'Popüler',
              badgeColor: const Color(0xFF61DE8A),
              onTap: () {},
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _HighlightCard(
              theme: theme,
              title: 'Priz Tamiri',
              subtitle: 'Elektrik',
              price: '₺350',
              badge: 'Yeni',
              badgeColor: const Color(0xFFD6E3FF),
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }
}

// -- SERVICE LIST --
class _ServiceList extends StatelessWidget {
  const _ServiceList({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        children: [
          _ServiceListItem(
            theme: theme,
            imageColor: AppColors.surfaceVariant,
            title: 'Su Tesisatı Onarımı',
            subtitle: 'Tesisat - Kadıköy',
            info: '₺500',
            badge: '3 teklif',
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _ServiceListItem(
            theme: theme,
            imageColor: AppColors.surfaceVariant,
            title: 'Klima Montajı',
            subtitle: 'Teknik Servis - Ataşehir',
            info: '₺1.800',
            badge: '5 teklif',
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

// -- BOTTOM NAV --
class _BottomNav extends ConsumerWidget {
  const _BottomNav({required this.navIndex});
  final int navIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                  icon: Icons.home_rounded, label: 'Anasayfa', index: 0),
              _NavItem(
                  icon: Icons.search_rounded, label: 'Keşfet', index: 1),
              _NavItem(
                  icon: Icons.work_outline_rounded,
                  label: 'İşlerim',
                  index: 2),
              _NavItem(
                  icon: Icons.chat_outlined,
                  label: 'Mesajlar',
                  index: 3),
              _NavItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Profil',
                  index: 4),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends ConsumerWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
  });

  final IconData icon;
  final String label;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(_selectedNavIndexProvider);
    final isSelected = index == currentIndex;
    final color = isSelected ? AppColors.primary : AppColors.textSecondary;

    return GestureDetector(
      onTap: () =>
          ref.read(_selectedNavIndexProvider.notifier).state = index,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        label: label,
        selected: isSelected,
        button: true,
        child: SizedBox(
          width: 56,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: isSelected
                    ? BoxDecoration(
                        color: const Color(0xFFFFDBCC),
                        borderRadius: BorderRadius.circular(16),
                      )
                    : null,
                child: Icon(
                  isSelected ? _filledVariant(icon) : icon,
                  size: 20,
                  color: isSelected
                      ? const Color(0xFFA04100)
                      : color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _filledVariant(IconData icon) {
    return switch (icon) {
      Icons.home_rounded => Icons.home_filled,
      Icons.search_rounded => Icons.search,
      Icons.work_outline_rounded => Icons.work_rounded,
      Icons.chat_outlined => Icons.chat_rounded,
      Icons.person_outline_rounded => Icons.person_rounded,
      _ => icon,
    };
  }
}

// -- REUSABLE CARD WIDGETS --

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    required this.theme,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.badge,
    required this.badgeColor,
    this.onTap,
  });

  final ThemeData theme;
  final String title;
  final String subtitle;
  final String price;
  final String badge;
  final Color badgeColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      elevation: 1,
      shadowColor: AppColors.shadow,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 142),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(Icons.home_repair_service_rounded,
                        size: 24, color: AppColors.text),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: theme.textTheme.labelLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(subtitle,
                            style: theme.textTheme.labelMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: badgeColor == const Color(0xFFD6E3FF)
                            ? AppColors.primary
                            : AppColors.text,
                      ),
                    ),
                  ),
                  Text(price,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.tertiary,
                      )),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceListItem extends StatelessWidget {
  const _ServiceListItem({
    required this.theme,
    required this.imageColor,
    required this.title,
    required this.subtitle,
    required this.info,
    required this.badge,
    this.onTap,
  });

  final ThemeData theme;
  final Color imageColor;
  final String title;
  final String subtitle;
  final String info;
  final String badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      elevation: 1,
      shadowColor: AppColors.shadow,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: imageColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.home_repair_service_rounded,
                    size: 28, color: AppColors.textMuted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                      style: theme.textTheme.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(subtitle,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD6E3FF),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        badge,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                info,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.tertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
