import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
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
import 'profile_tab_portfolio.dart';
import 'profile_tab_helpers.dart';

class ProviderBody extends StatefulWidget {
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
  State<ProviderBody> createState() => ProviderBodyState();
}


class ProviderBodyState extends State<ProviderBody> {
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
          onPressed: () => context.push(
            RoutePaths.profileEdit,
            extra: widget.profile,
          ),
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
          icon: Icons.folder_rounded,
          title: 'Belgeler & Portfolyo',
          children: [
            InfoRow(
              label: 'Belge Durumu',
              trailing: documentsBadge(widget.documents),
            ),
            const ProfileDivider(),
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
                yield DocRow(
                  icon: Icons.article_rounded,
                  title: document.title ?? document.documentType ?? 'Belge',
                  subtitle: document.status.label,
                );
                yield const ProfileDivider();
              }),
            const InfoRow(label: 'Çalışma Galerisi'),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: widget.portfolioCollections.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.photo_library_outlined,
                            size: 18,
                            color: AppColors.textMuted.withValues(alpha: 0.6),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          const Text(
                            'Henüz portfolyo eklenmemiş',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => context.push(
                              RoutePaths.portfolioEdit,
                              extra: widget.pp?.id,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xxs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                              ),
                              child: const Text(
                                'Ekle',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : SizedBox(
                      height: 140,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.portfolioCollections.length + 1,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.xs),
                        itemBuilder: (context, index) {
                          if (index < widget.portfolioCollections.length) {
                            final collection =
                                widget.portfolioCollections[index];
                            final images = widget.portfolioItems
                                .where(
                                    (i) => i.collectionId == collection.id)
                                .toList();
                            return _PortfolioCollectionThumb(
                              collection: collection,
                              images: images,
                              onTap: () {
                                if (images.isNotEmpty) {
                                  _openPortfolioViewer(
                                    context,
                                    images,
                                    0,
                                  );
                                }
                              },
                            );
                          }
                          return GestureDetector(
                            onTap: () => context.push(
                              RoutePaths.portfolioEdit,
                              extra: widget.pp?.id,
                            ),
                            child: Container(
                              width: 120,
                              height: 140,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                border: Border.all(
                                  color: AppColors.border
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.06),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.sm,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.add_rounded,
                                      size: 20,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xxs),
                                  const Text(
                                    'Yönet',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.sm),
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
              onTap: () =>
                  context.push(RoutePaths.providerPromotionNew),
            ),
            const ProfileDivider(),
            MenuRow(
              title: 'Kampanyalarım',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              onTap: () =>
                  context.push(RoutePaths.providerCampaigns),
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
                        colors: [
                          Color(0xFFFFB366),
                          AppColors.secondary,
                        ],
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


class _PortfolioCollectionThumb extends StatelessWidget {
  const _PortfolioCollectionThumb({
    required this.collection,
    required this.images,
    required this.onTap,
  });

  final PortfolioCollection collection;
  final List<PortfolioItem> images;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final firstImage = images.isNotEmpty ? images.first : null;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 120,
        height: 140,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  width: 120,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: firstImage != null
                      ? AppCachedImage(
                          imageUrl: firstImage.imageUrl,
                          fit: BoxFit.cover,
                        )
                      : const Icon(
                          Icons.image_outlined,
                          color: AppColors.textMuted,
                          size: 32,
                        ),
                ),
                if (images.length > 1)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '+${images.length - 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              collection.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
                height: 1.2,
              ),
            ),
            if (images.isEmpty)
              Text(
                'Görsel yok',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textMuted.withValues(alpha: 0.7),
                  height: 1.2,
                ),
              ),
          ],
        ),
      ),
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
      pageBuilder: (context, _, _) => _PortfolioViewer(
        items: items,
        initialIndex: initialIndex,
      ),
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
            child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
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

