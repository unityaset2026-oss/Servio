import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/services/fcm_initializer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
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
import 'provider_srv_section.dart';
import 'provider_portfolio_section.dart';

class ProviderBody extends ConsumerStatefulWidget {
  const ProviderBody({
    super.key,
    required this.profile,
    required this.pp,
    required this.onLogout,
    required this.onDeleteAccount,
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
  final VoidCallback onDeleteAccount;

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

    final itemsByCollection = <String, List<PortfolioItem>>{};
    for (final item in widget.portfolioItems) {
      if (item.collectionId != null) {
        itemsByCollection.putIfAbsent(item.collectionId!, () => []).add(item);
      }
    }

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
        const ProviderSrvSection(),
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
              child: ProviderPortfolioSection(
                collections: widget.portfolioCollections,
                itemsByCollection: itemsByCollection,
                providerProfileId: widget.pp?.id,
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
        const SizedBox(height: AppSpacing.sm),
        DeleteAccountButton(onTap: widget.onDeleteAccount),
      ],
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
