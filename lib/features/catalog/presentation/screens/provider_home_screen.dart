import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/router/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../emergency/presentation/controllers/emergency_providers.dart';
import '../../../jobs/domain/job.dart';
import '../../../jobs/domain/job_status.dart';
import '../../../offers/domain/offer.dart';
import '../../../offers/domain/offer_status.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../srv_points/presentation/controllers/srv_providers.dart';
import '../controllers/provider_home_provider.dart';
import '../widgets/home_identity_widgets.dart';
import '../widgets/home_job_card.dart';
import '../widgets/home_section_header.dart';
import '../widgets/home_stat_card.dart';

class ProviderHomeScreen extends ConsumerWidget {
  const ProviderHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileSetupControllerProvider);
    final isUnderReview =
        profileState.providerVerificationStatus != null &&
        !profileState.isCompleted;

    final homeData = ref.watch(providerHomeDataProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(providerHomeDataProvider);
        ref.invalidate(emergencyJobCountProvider);
      },
      child: CustomScrollView(
        slivers: [
          const _ProviderSliverHeader(),
          const _ProviderGreeting(),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          if (isUnderReview) ...[
            const SliverToBoxAdapter(child: _ProviderReviewBanner()),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          ],
          SliverToBoxAdapter(child: _StatsRow(homeData: homeData)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          const SliverToBoxAdapter(child: _SrvDiscountRequestsBanner()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          const SliverToBoxAdapter(child: _CampaignBanner()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          SliverToBoxAdapter(
            child: HomeSectionHeader(title: context.l10n.activeJobs),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          SliverToBoxAdapter(child: _ActiveJobList(homeData: homeData)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          const SliverToBoxAdapter(child: _EmergencyJobsBanner()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          const SliverToBoxAdapter(child: _NearbyRequestsHeader()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          SliverToBoxAdapter(child: _AvailableJobList(homeData: homeData)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          SliverToBoxAdapter(
            child: HomeSectionHeader(title: context.l10n.recentOffers),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          SliverToBoxAdapter(child: _RecentOfferList(homeData: homeData)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        ],
      ),
    );
  }
}

class _NearbyRequestsHeader extends StatelessWidget {
  const _NearbyRequestsHeader();

  @override
  Widget build(BuildContext context) {
    return HomeSectionHeader(
      title: context.l10n.nearbyRequests,
      actionLabel: context.l10n.viewAll,
      onActionTap: () => NavigationShellProvider.of(context)?.goToTab(1),
    );
  }
}

class _ProviderReviewBanner extends StatelessWidget {
  const _ProviderReviewBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.schedule_rounded, color: AppColors.secondary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                context.l10n.providerReviewBanner,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderSliverHeader extends StatelessWidget {
  const _ProviderSliverHeader();

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      floating: false,
      backgroundColor: AppColors.primary,
      surfaceTintColor: AppColors.primary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      title: const HomeServioWordmark(),
    );
  }
}

class _ProviderGreeting extends ConsumerWidget {
  const _ProviderGreeting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);
    final uid = auth.session?.user.id;

    String name = '';
    String location = '';

    if (uid != null) {
      final view = ref.watch(profileViewProvider(uid)).valueOrNull;
      if (view?.profile != null) {
        final p = view!.profile!;
        name = p.fullName;
        if (p.district != null && p.city != null) {
          location = '${p.district}, ${p.city}';
        }
      }
    }

    if (name.isEmpty) name = auth.session?.user.fullName ?? '';

    return SliverToBoxAdapter(
      child: Container(
        color: AppColors.primary,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                HomeRolePill(label: context.l10n.serviceProvider),
                IconButton(
                  tooltip: context.l10n.notifications,
                  color: AppColors.surface,
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => context.push(RoutePaths.notifications),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text.rich(
              TextSpan(
                text: name.isNotEmpty ? context.l10n.helloNamePrefix : '',
                children: [
                  if (name.isNotEmpty)
                    TextSpan(
                      text: name,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                ],
              ),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.surface,
              ),
            ),
            if (location.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                location,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.surface.withValues(alpha: 0.75),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.homeData});

  final AsyncValue<ProviderHomeData> homeData;

  @override
  Widget build(BuildContext context) {
    final data = homeData.valueOrNull;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: HomeStatCard(
              label: context.l10n.activeJob,
              value: data != null ? '${data.activeJobCount}' : '-',
              icon: Icons.work_rounded,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: HomeStatCard(
              label: context.l10n.newRequest,
              value: data != null ? '${data.availableJobCount}' : '-',
              icon: Icons.near_me_rounded,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: HomeStatCard(
              label: context.l10n.rating,
              value: data != null && data.avgRating > 0
                  ? data.avgRating.toStringAsFixed(1)
                  : '-',
              icon: Icons.star_rounded,
              color: AppColors.tertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveJobList extends StatelessWidget {
  const _ActiveJobList({required this.homeData});

  final AsyncValue<ProviderHomeData> homeData;

  @override
  Widget build(BuildContext context) {
    return homeData.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (data) {
        if (data.activeJobs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              context.l10n.noActiveJobs,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          );
        }
        return _JobList(jobs: data.activeJobs);
      },
    );
  }
}

class _AvailableJobList extends StatelessWidget {
  const _AvailableJobList({required this.homeData});

  final AsyncValue<ProviderHomeData> homeData;

  @override
  Widget build(BuildContext context) {
    return homeData.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (data) {
        if (data.availableJobs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              context.l10n.noSuitableRequests,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          );
        }
        return _JobList(jobs: data.availableJobs);
      },
    );
  }
}

class _RecentOfferList extends StatelessWidget {
  const _RecentOfferList({required this.homeData});

  final AsyncValue<ProviderHomeData> homeData;

  @override
  Widget build(BuildContext context) {
    return homeData.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (data) {
        if (data.recentOffers.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              context.l10n.noOffersYet,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          );
        }
        return _OfferList(offers: data.recentOffers);
      },
    );
  }
}

class _JobList extends StatelessWidget {
  const _JobList({required this.jobs});

  final List<Job> jobs;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: jobs.map((job) {
          final location = [
            if (job.district != null && job.district!.isNotEmpty) job.district!,
            if (job.city != null && job.city!.isNotEmpty) job.city!,
          ].join(', ');

          final budgetMin = job.budgetMin;
          final budgetMax = job.budgetMax;
          final priceStr = budgetMin != null && budgetMax != null
              ? '₺${budgetMin.toStringAsFixed(0)} - ₺${budgetMax.toStringAsFixed(0)}'
              : context.l10n.budgetNotSpecified;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: HomeJobCard(
              title: job.title,
              location: location,
              price: priceStr,
              status: _jobStatusLabel(context, job.status),
              remainingText: job.preferredDate != null
                  ? '${job.preferredDate!.day}/${job.preferredDate!.month}'
                  : '',
              isUrgent: job.isUrgent,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _OfferList extends StatelessWidget {
  const _OfferList({required this.offers});

  final List<Offer> offers;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: offers.map((offer) {
          final priceStr = '₺${offer.price.toStringAsFixed(0)}';
          String statusLabel;
          switch (offer.status) {
            case OfferStatus.pending:
              statusLabel = context.l10n.offerSent;
            case OfferStatus.accepted:
              statusLabel = context.l10n.offerAccepted;
            case OfferStatus.rejected:
              statusLabel = context.l10n.offerRejected;
            case OfferStatus.cancelled:
              statusLabel = context.l10n.cancelled;
          }

          final jobTitle = offer.job?.title ?? context.l10n.requests;
          final location = offer.job != null
              ? [
                  if (offer.job!.district != null &&
                      offer.job!.district!.isNotEmpty)
                    offer.job!.district!,
                  if (offer.job!.city != null && offer.job!.city!.isNotEmpty)
                    offer.job!.city!,
                ].join(', ')
              : '';

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: HomeJobCard(
              title: jobTitle,
              location: location,
              price: priceStr,
              status: statusLabel,
              remainingText: '',
            ),
          );
        }).toList(),
      ),
    );
  }
}

String _jobStatusLabel(BuildContext context, JobStatus status) {
  return switch (status) {
    JobStatus.pending => context.l10n.newRequestStatus,
    JobStatus.offered => context.l10n.receivingOffers,
    JobStatus.accepted => context.l10n.inProgress,
    JobStatus.inProgress => context.l10n.inProgress,
    JobStatus.completed => context.l10n.completed,
    JobStatus.cancelled => context.l10n.cancelled,
  };
}

class _EmergencyJobsBanner extends ConsumerWidget {
  const _EmergencyJobsBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileState = ref.watch(profileSetupControllerProvider);
    final isUnderReview =
        profileState.providerVerificationStatus != null &&
        !profileState.isCompleted;

    if (isUnderReview) return const SizedBox.shrink();

    final countAsync = ref.watch(emergencyJobCountProvider);
    final count = countAsync.valueOrNull ?? 0;

    final subtitle = count > 0
        ? context.l10n.emergencyCallCount(count)
        : context.l10n.nearbyEmergencyRequests;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Material(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => context.push(RoutePaths.providerEmergencyJobs),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.surface,
                  child: Icon(Icons.bolt_rounded, color: AppColors.secondary),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.emergencyCalls,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.surface.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                if (count > 0)
                  Container(
                    margin: const EdgeInsets.only(right: AppSpacing.sm),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '$count',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.surface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.surface,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SrvDiscountRequestsBanner extends ConsumerWidget {
  const _SrvDiscountRequestsBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileSetupControllerProvider);
    final isUnderReview =
        profileState.providerVerificationStatus != null &&
        !profileState.isCompleted;

    if (isUnderReview) return const SizedBox.shrink();

    final requestsAsync = ref.watch(providerIncomingTransfersProvider);
    final pendingCount =
        requestsAsync.valueOrNull?.where((r) => r.status == 'pending').length ??
        0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Material(
        color: pendingCount > 0
            ? AppColors.warning.withValues(alpha: 0.08)
            : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => context.push(RoutePaths.providerSrvDiscountRequests),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: pendingCount > 0
                      ? AppColors.warning
                      : AppColors.secondary,
                  child: const Icon(
                    Icons.discount_rounded,
                    color: AppColors.surface,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.incomingSrvDiscounts,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: AppColors.text),
                      ),
                      Text(
                        pendingCount > 0
                            ? context.l10n.pendingDiscountRequestCount(
                                pendingCount,
                              )
                            : context.l10n.noDiscountRequests,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (pendingCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '$pendingCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                const SizedBox(width: AppSpacing.xs),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CampaignBanner extends ConsumerWidget {
  const _CampaignBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileState = ref.watch(profileSetupControllerProvider);
    final isUnderReview =
        profileState.providerVerificationStatus != null &&
        !profileState.isCompleted;

    if (isUnderReview) return const SizedBox.shrink();

    final campaignsAsync = ref.watch(providerCampaignsProvider);
    final campaignCount = campaignsAsync.valueOrNull?.length ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Material(
        color: AppColors.tertiary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => context.push(RoutePaths.providerCampaigns),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.tertiary,
                  child: Icon(Icons.campaign_rounded, color: AppColors.surface),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.myCampaigns,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        campaignCount > 0
                            ? context.l10n.activeCampaignCount(campaignCount)
                            : context.l10n.createCampaignAttractCustomers,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
