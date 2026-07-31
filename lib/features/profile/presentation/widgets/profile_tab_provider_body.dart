import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/services/fcm_initializer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../reviews/domain/received_reviews_args.dart';
import '../../../reviews/domain/review.dart';
import '../../domain/profile.dart';
import '../../domain/provider_document.dart';
import '../../domain/provider_payment_details.dart';
import '../../domain/provider_profile.dart';
import '../../domain/provider_verification_status.dart';
import '../../../provider_portfolio/domain/portfolio_collection.dart';
import '../../../provider_portfolio/domain/portfolio_item.dart';

import 'profile_tab_shared_shell.dart';
import 'profile_tab_availability_card.dart';
import 'profile_tab_emergency_service_card.dart';
import 'profile_tab_stats.dart';
import 'profile_tab_section.dart';
import 'profile_tab_buttons.dart';
import 'profile_tab_helpers.dart';
import 'provider_srv_section.dart';
import 'provider_portfolio_section.dart';
import 'profile_language_selector.dart';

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
    this.onEmergencyServiceChanged,
  });
  final Profile profile;
  final ProviderProfile? pp;
  final String? categoryName;
  final ProviderPaymentDetails? paymentDetails;
  final List<ProviderDocument> documents;
  final List<PortfolioCollection> portfolioCollections;
  final List<PortfolioItem> portfolioItems;
  final Future<bool> Function(bool value)? onAvailabilityChanged;
  final Future<bool> Function(bool value)? onEmergencyServiceChanged;
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;

  @override
  ConsumerState<ProviderBody> createState() => ProviderBodyState();
}

class ProviderBodyState extends ConsumerState<ProviderBody> {
  late bool _available;
  late bool _emergencyService;

  @override
  void initState() {
    super.initState();
    _available = widget.pp?.isAvailable ?? true;
    _emergencyService = widget.pp?.emergencyService ?? false;
  }

  @override
  void didUpdateWidget(covariant ProviderBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pp?.isAvailable != widget.pp?.isAvailable) {
      _available = widget.pp?.isAvailable ?? true;
    }
    if (oldWidget.pp?.emergencyService != widget.pp?.emergencyService) {
      _emergencyService = widget.pp?.emergencyService ?? false;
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

  Future<void> _setEmergencyService(bool value) async {
    final previous = _emergencyService;
    setState(() => _emergencyService = value);

    final didUpdate =
        await widget.onEmergencyServiceChanged?.call(value) ?? false;
    if (!didUpdate && mounted) {
      setState(() => _emergencyService = previous);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
            ProfilePill.green(l10n.verifiedProvider)
          else
            ProfilePill.white(
              p?.verificationStatus.localizedLabel(context) ??
                  l10n.noApplication,
            ),
        ],
      ),
      onEntered: () => requestNotificationPermissionForCurrentUser(ref),
      children: [
        StatsRow(
          items: [
            (Icons.star_rounded, '', l10n.rating, AppColors.warning),
            (Icons.work_rounded, '', l10n.jobs, AppColors.primary),
            (Icons.reviews_rounded, '', l10n.reviews, AppColors.tertiary),
          ],
          values: [rating, jobs, reviews],
        ),
        const SizedBox(height: AppSpacing.lg),
        ProfileSection(
          icon: Icons.rate_review_rounded,
          title: l10n.review,
          children: [
            MenuRow(
              title: 'Bana yapılan değerlendirmeler',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    p != null && p.totalReviews > 0
                        ? '${p.avgRating.toStringAsFixed(1)} (${p.totalReviews})'
                        : l10n.noneYet,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
              onTap: () => context.push(
                RoutePaths.receivedReviews,
                extra: ReceivedReviewsArgs(
                  revieweeId: widget.profile.id,
                  targetType: ReviewTargetType.provider,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AvailabilityCard(
          available: _available,
          onChanged: widget.onAvailabilityChanged == null
              ? null
              : (value) => _setAvailability(value),
        ),
        const SizedBox(height: AppSpacing.lg),
        EmergencyServiceCard(
          enabled: _emergencyService,
          onChanged: widget.onEmergencyServiceChanged == null
              ? null
              : (value) => _setEmergencyService(value),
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
          title: l10n.businessAndExpertise,
          children: [
            InfoRow(label: l10n.categories),
            const SizedBox(height: AppSpacing.sm),
            ProfileSub(
              child: categoryLabels.isEmpty
                  ? Text(
                      l10n.categoryNotProvided,
                      style: const TextStyle(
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
            InfoRow(label: l10n.serviceArea),
            const SizedBox(height: AppSpacing.xxs),
            ProfileSub(
              child: Text(
                widget.profile.district != null && widget.profile.city != null
                    ? '${widget.profile.district}, ${widget.profile.city}'
                    : l10n.locationNotProvided,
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
                        ? l10n.emergencyServiceRadiusWithKm(
                            (p?.emergencyRadiusKm ?? 5).toStringAsFixed(0),
                          )
                        : l10n.emergencyServiceClosed,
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
          title: l10n.financialInfo,
          children: [
            InfoRow(
              label: l10n.subMerchant,
              trailing: p?.isVerified ?? false
                  ? ProfileBadge.green(l10n.approved)
                  : ProfileBadge.orange(l10n.underReview),
            ),
            const ProfileDivider(),
            InfoRow(
              label: 'IBAN',
              trailing: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: Text(
                  maskIban(
                    widget.paymentDetails?.iban,
                    emptyLabel: l10n.ibanNotProvided,
                  ),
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
          title: l10n.portfolio,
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
          title: l10n.srvAndVisibility,
          children: [
            MenuRow(
              title: l10n.srvWallet,
              trailing: const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              onTap: () => context.push(RoutePaths.srvWallet),
            ),
            const ProfileDivider(),
            MenuRow(
              title: l10n.promoteMyProfile,
              trailing: const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              onTap: () => context.push(RoutePaths.providerPromotionNew),
            ),
            const ProfileDivider(),
            MenuRow(
              title: l10n.myCampaigns,
              trailing: const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              onTap: () => context.push(RoutePaths.providerCampaigns),
            ),
            const ProfileDivider(),
            MenuRow(
              title: l10n.incomingSrvDiscounts,
              trailing: const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              onTap: () => context.push(RoutePaths.providerSrvDiscountRequests),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ProfileSection(
          icon: Icons.settings_rounded,
          title: context.l10n.appSettings,
          children: [
            ProfileLanguageSelector(profile: widget.profile),
            const ProfileDivider(),
            MenuRow(
              title: l10n.notificationSettings,
              onTap: () => context.push(RoutePaths.notificationSettings),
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

extension on ProviderVerificationStatus {
  String localizedLabel(BuildContext context) {
    return label(context.l10n);
  }
}
