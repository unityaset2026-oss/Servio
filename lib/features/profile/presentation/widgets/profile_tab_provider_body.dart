import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/services/fcm_initializer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../../../features/srv_points/presentation/controllers/srv_providers.dart';
import '../../domain/profile.dart';
import '../../domain/provider_document.dart';
import '../../domain/provider_payment_details.dart';
import '../../domain/provider_profile.dart';
import '../../domain/provider_verification_status.dart';
import '../../../provider_portfolio/domain/portfolio_collection.dart';
import '../../../provider_portfolio/domain/portfolio_item.dart';

import 'profile_tab_shared_shell.dart';
import 'profile_tab_availability_card.dart';
import 'profile_tab_stats.dart';
import 'profile_tab_section.dart';
import 'profile_tab_buttons.dart';
import 'profile_tab_helpers.dart';

class ProviderBody extends ConsumerStatefulWidget {
  const ProviderBody({
    super.key,
    required this.profile,
    required this.pp,
    required this.onLogout,
    this.categoryName,
    this.paymentDetails,
    this.documents = const <ProviderDocument>[],
    this.portfolioCollections = const <PortfolioCollection>[],
    this.portfolioItems = const <PortfolioItem>[],
    this.onAvailabilityChanged,
  });
  final Profile profile;
  final ProviderProfile? pp;
  final String? categoryName;
  final ProviderPaymentDetails? paymentDetails;
  final List<ProviderDocument> documents;
  final List<PortfolioCollection> portfolioCollections;
  final List<PortfolioItem> portfolioItems;
  final Future<bool> Function(bool value)? onAvailabilityChanged;
  final VoidCallback onLogout;

  @override
  ConsumerState<ProviderBody> createState() => ProviderBodyState();
}

class ProviderBodyState extends ConsumerState<ProviderBody> {
  late bool _available;

  @override
  void initState() {
    super.initState();
    _available = widget.pp?.isAvailable ?? true;
  }

  @override
  void didUpdateWidget(covariant ProviderBody oldWidget) {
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
      if (isNotBlank(widget.categoryName)) widget.categoryName!.trim(),
      if (isNotBlank(p?.title)) p!.title.trim(),
    ];

    return ProfileShell(
      hero: HeroBase(
        initials: getInitials(widget.profile.fullName),
        name: widget.profile.fullName,
        avatarUrl: widget.profile.avatarUrl,
        pills: [
          if (p?.verificationStatus == ProviderVerificationStatus.approved)
            const ProfilePill.green('Doğrulanmış Usta')
          else
            ProfilePill.white(p?.verificationStatus.label ?? 'Başvuru yok'),
        ],
      ),
      onEntered: () => requestNotificationPermissionForCurrentUser(ref),
      children: [
        StatsRow(
          items: const [
            (Icons.star_rounded, '', 'Puan', AppColors.warning),
            (Icons.work_rounded, '', 'İş', AppColors.primary),
            (Icons.reviews_rounded, '', 'Yorum', AppColors.tertiary),
          ],
          values: [rating, jobs, reviews],
        ),
        const SizedBox(height: AppSpacing.lg),
        AvailabilityCard(
          available: _available,
          onChanged: widget.onAvailabilityChanged == null
              ? null
              : (value) => _setAvailability(value),
        ),
        const SizedBox(height: AppSpacing.lg),
        const _ProviderSrvSection(),
        const SizedBox(height: AppSpacing.lg),
        EditButton(
          onPressed: () =>
              context.push(RoutePaths.profileEdit, extra: widget.profile),
        ),
        const SizedBox(height: AppSpacing.lg),
        ProfileSection(
          icon: Icons.business_rounded,
          title: 'İşletme & Yetkinlik',
          children: [
            const InfoRow(label: 'Kategoriler'),
            const SizedBox(height: AppSpacing.sm),
            ProfileSub(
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
                          .map((c) => ProfileChip(label: c))
                          .toList(),
                    ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const InfoRow(label: 'Hizmet Bölgesi'),
            const SizedBox(height: AppSpacing.xxs),
            ProfileSub(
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
            ProfileSub(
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
        ProfileSection(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Finansal Bilgiler',
          children: [
            InfoRow(
              label: 'Alt Üye İşyeri',
              trailing: p?.isVerified ?? false
                  ? const ProfileBadge.green('Onaylı')
                  : const ProfileBadge.orange('İncelemede'),
            ),
            const ProfileDivider(),
            InfoRow(
              label: 'IBAN',
              trailing: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: Text(
                  maskIban(widget.paymentDetails?.iban),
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
        ProfileSection(
          icon: Icons.photo_library_rounded,
          title: 'Portfolyo',
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: widget.portfolioCollections.isEmpty
                  ? _PortfolioEmptyPlaceholder(
                      onTap: () => context.push(
                        RoutePaths.portfolioEdit,
                        extra: widget.pp?.id,
                      ),
                    )
                  : _PortfolioGallery(
                      collections: widget.portfolioCollections,
                      itemsByCollection: () {
                        final map = <String, List<PortfolioItem>>{};
                        for (final item in widget.portfolioItems) {
                          if (item.collectionId != null) {
                            map
                                .putIfAbsent(item.collectionId!, () => [])
                                .add(item);
                          }
                        }
                        return map;
                      }(),
                      onTapCollection: (collection, images) {
                        if (images.isNotEmpty) {
                          _openPortfolioViewer(context, images, 0);
                        }
                      },
                      onManage: () => context.push(
                        RoutePaths.portfolioEdit,
                        extra: widget.pp?.id,
                      ),
                    ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ProfileSection(
          icon: Icons.stars_rounded,
          title: 'SRV & Görünürlük',
          children: [
            MenuRow(
              title: 'SRV Cüzdanım',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              onTap: () => context.push(RoutePaths.srvWallet),
            ),
            const ProfileDivider(),
            MenuRow(
              title: 'Profilimi Öne Çıkar',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              onTap: () => context.push(RoutePaths.providerPromotionNew),
            ),
            const ProfileDivider(),
            MenuRow(
              title: 'Kampanyalarım',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              onTap: () => context.push(RoutePaths.providerCampaigns),
            ),
            const ProfileDivider(),
            MenuRow(
              title: 'Gelen SRV İndirimleri',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              onTap: () => context.push(RoutePaths.providerSrvDiscountRequests),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        LogoutButton(onTap: widget.onLogout),
      ],
    );
  }
}

// ─── SRV WALLET CARD ──────────────────────────────────────

class _ProviderSrvSection extends ConsumerWidget {
  const _ProviderSrvSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAsync = ref.watch(providerWalletProvider);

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
                          'SRV Cüzdanım',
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

class DocRow extends StatelessWidget {
  const DocRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final indent = profileIndent(context);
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

class _PortfolioGallery extends StatelessWidget {
  const _PortfolioGallery({
    required this.collections,
    required this.itemsByCollection,
    required this.onTapCollection,
    required this.onManage,
  });

  final List<PortfolioCollection> collections;
  final Map<String, List<PortfolioItem>> itemsByCollection;
  final void Function(PortfolioCollection, List<PortfolioItem>) onTapCollection;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: collections.map((collection) {
            final images = itemsByCollection[collection.id] ?? [];
            return _PortfolioGridCard(
              collection: collection,
              images: images,
              onTap: () => onTapCollection(collection, images),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: OutlinedButton.icon(
            onPressed: onManage,
            icon: const Icon(Icons.edit_rounded, size: 16),
            label: const Text('Portfolyoyu Yönet'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary.withValues(alpha: 0.2)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PortfolioGridCard extends StatelessWidget {
  const _PortfolioGridCard({
    required this.collection,
    required this.images,
    required this.onTap,
  });

  final PortfolioCollection collection;
  final List<PortfolioItem> images;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth =
        (screenWidth - AppSpacing.lg * 2 - AppSpacing.md * 2 - AppSpacing.sm) /
        2;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardWidth,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.35)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Container(
                    color: AppColors.surfaceVariant,
                    child: images.isNotEmpty
                        ? AppCachedImage(
                            imageUrl: images.first.imageUrl,
                            fit: BoxFit.cover,
                          )
                        : Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 28,
                              color: AppColors.textMuted.withValues(alpha: 0.4),
                            ),
                          ),
                  ),
                ),
                if (images.length > 1)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.photo_library_rounded,
                            color: Colors.white,
                            size: 10,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${images.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      AppSpacing.xl,
                      AppSpacing.sm,
                      AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Text(
                      collection.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (collection.description != null &&
                collection.description!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.xs,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: Text(
                  collection.description!.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    height: 1.3,
                  ),
                ),
              )
            else
              const SizedBox(height: AppSpacing.xs),
          ],
        ),
      ),
    );
  }
}

class _PortfolioEmptyPlaceholder extends StatelessWidget {
  const _PortfolioEmptyPlaceholder({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Icon(
            Icons.photo_camera_outlined,
            size: 24,
            color: AppColors.primary.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Henüz portfolyo eklenmemiş',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Yaptığınız işleri görsellerle sergileyerek\nmüşterilerinize güven verin.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary.withValues(alpha: 0.8),
            height: 1.4,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: FilledButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
            label: const Text('Portfolyo Oluştur'),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

void _openPortfolioViewer(
  BuildContext context,
  List<PortfolioItem> items,
  int initialIndex,
) {
  Navigator.of(context).push(
    PageRouteBuilder(
      opaque: false,
      barrierColor: Colors.black87,
      pageBuilder: (context, _, _) =>
          _PortfolioViewer(items: items, initialIndex: initialIndex),
    ),
  );
}

class _PortfolioViewer extends StatefulWidget {
  const _PortfolioViewer({required this.items, required this.initialIndex});

  final List<PortfolioItem> items;
  final int initialIndex;

  @override
  State<_PortfolioViewer> createState() => _PortfolioViewerState();
}

class _PortfolioViewerState extends State<_PortfolioViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.items[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.close_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${_currentIndex + 1} / ${widget.items.length}',
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        centerTitle: true,
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.items.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) {
          final current = widget.items[index];
          return InteractiveViewer(
            maxScale: 4,
            child: Center(
              child: AppCachedImage(
                imageUrl: current.imageUrl,
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
      bottomSheet: (item.title != null || item.description != null)
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.85),
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.title != null && item.title!.trim().isNotEmpty)
                      Text(
                        item.title!.trim(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    if (item.description != null &&
                        item.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        item.description!.trim(),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.75),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
