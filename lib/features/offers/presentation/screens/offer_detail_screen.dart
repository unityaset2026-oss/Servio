import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../auth/domain/user_role.dart';
import '../../../jobs/presentation/controllers/job_providers.dart';
import '../../../jobs/presentation/controllers/post_acceptance_controller.dart';
import '../../../jobs/presentation/widgets/job_detail_section.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../srv_points/presentation/controllers/srv_action_controller.dart';
import '../../../srv_points/presentation/controllers/srv_providers.dart';
import '../../../srv_points/domain/campaign.dart';
import '../../domain/offer.dart';
import '../../domain/offer_status.dart';
import '../controllers/offer_providers.dart';
import '../widgets/offer_detail_actions_section.dart';
import '../widgets/offer_detail_appointment_section.dart';
import '../widgets/offer_detail_payment_section.dart';
import '../widgets/offer_detail_profile_section.dart';
import '../widgets/offer_detail_section_loading.dart';
import '../widgets/offer_detail_stat.dart';
import '../widgets/offer_status_chip.dart';

class OfferDetailScreen extends ConsumerWidget {
  const OfferDetailScreen({super.key, this.offer, this.offerId})
    : assert(offer != null || offerId != null);

  final Offer? offer;
  final String? offerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    if (offer == null && offerId != null) {
      final offerAsync = ref.watch(offerByIdProvider(offerId!));
      return offerAsync.when(
        data: (resolved) {
          if (resolved == null) {
            return Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                title: Text(l10n.offerDetailTitle),
                backgroundColor: AppColors.background,
                foregroundColor: AppColors.text,
              ),
              body: Center(child: Text(l10n.requestNotFoundShort)),
            );
          }
          return _buildContent(context, ref, resolved);
        },
        loading: () => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(l10n.offerDetailTitle),
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.text,
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(l10n.offerDetailTitle),
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.text,
          ),
          body: Center(child: Text(context.l10n.errorWithMessage(e.toString()))),
        ),
      );
    }

    if (offer == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(l10n.offerDetailTitle),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
        ),
        body: Center(child: Text(l10n.requestNotFoundShort)),
      );
    }

    return _buildContent(context, ref, offer!);
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, Offer offer) {
    final l10n = context.l10n;
    final currencyFormat = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '\u20BA',
    );
    final dateFormat = DateFormat('d MMMM yyyy, HH:mm', l10n.localeName);

    final profileState = ref.watch(profileSetupControllerProvider);
    final isUserProvider =
        profileState.selectedRole == UserRole.provider ||
        offer.customerProfile != null;

    final isAccepted = offer.status == OfferStatus.accepted;

    // Load job if missing from offer
    final jobAsync = offer.job != null
        ? AsyncValue.data(offer.job)
        : ref.watch(jobByIdProvider(offer.jobId));

    final postAcceptanceState = isAccepted
        ? ref.watch(postAcceptanceControllerProvider((offer.jobId, offer)))
        : null;

    final providerProfileByIdAsync = !isUserProvider
        ? ref.watch(providerProfileByIdProvider(offer.providerId))
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.offerDetailTitle),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (isAccepted) {
            await ref
                .read(
                  postAcceptanceControllerProvider((
                    offer.jobId,
                    offer,
                  )).notifier,
                )
                .refresh();
          }
          ref.invalidate(jobByIdProvider(offer.jobId));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusHeader(offer, l10n),
              const SizedBox(height: AppSpacing.lg),

              // Profile Section (Customer for Provider, Provider for Customer)
              OfferDetailProfileSection(
                offer: offer,
                jobAsync: jobAsync,
                postAcceptanceState: postAcceptanceState,
                providerProfileByIdAsync: providerProfileByIdAsync,
                isUserProvider: isUserProvider,
              ),

              const SizedBox(height: AppSpacing.md),

              // Campaign / Loyalty / SRV Discount info
              if (!isUserProvider) ...[
                _buildDiscountInfo(context, ref, offer, jobAsync),
                const SizedBox(height: AppSpacing.md),
              ],

              // Accepted Offer Actions Section
              if (isAccepted && postAcceptanceState != null) ...[
                OfferDetailActionsSection(offer: offer),
                const SizedBox(height: AppSpacing.md),
              ],

              // Appointment Section (if accepted)
              if (isAccepted && postAcceptanceState != null) ...[
                if (postAcceptanceState.isLoading)
                  const OfferDetailSectionLoading()
                else ...[
                  OfferDetailAppointmentSection(
                    state: postAcceptanceState,
                    offer: offer,
                    isUserProvider: isUserProvider,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OfferDetailPaymentSection(state: postAcceptanceState),
                ],
                const SizedBox(height: AppSpacing.md),
              ],

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: const Icon(
                            Icons.receipt_long_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          l10n.offerInfo,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.offerAmount,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  currencyFormat.format(offer.price),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        if (offer.estimatedDuration != null) ...[
                          Expanded(
                            child: OfferDetailStat(
                              icon: Icons.timer_outlined,
                              label: l10n.estimatedDuration,
                              value: offer.estimatedDuration!,
                            ),
                          ),
                          Container(
                            height: 32,
                            width: 1,
                            color: AppColors.border,
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                          ),
                        ],
                        Expanded(
                          child: OfferDetailStat(
                            icon: Icons.calendar_today_outlined,
                            label: l10n.offerDate,
                            value: offer.createdAt != null
                                ? dateFormat.format(offer.createdAt!)
                                : '\u2014',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (offer.description != null &&
                  offer.description!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                JobDetailSection(
                  icon: Icons.notes_rounded,
                  title: l10n.offerDescription,
                  children: [
                    Text(
                      offer.description!,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],

              // Job Details Section (Small summary)
              jobAsync.when(
                data: (job) {
                  if (job == null) return const SizedBox.shrink();
                  return Column(
                    children: [
                      const SizedBox(height: AppSpacing.md),
                      JobDetailSection(
                        icon: Icons.work_outline_rounded,
                        title: l10n.relatedRequest,
                        children: [
                          Text(
                            job.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          if (job.description != null)
                            Text(
                              job.description!,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textMuted,
                              ),
                            ),
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton(
                              onPressed: () => context.push(
                                RoutePaths.jobDetail,
                                extra: job,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(
                                  color: AppColors.primary,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md,
                                  ),
                                ),
                              ),
                              child: Text(
                                l10n.viewRequestDetails,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusHeader(Offer offer, dynamic l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          l10n.offerStatusLabel,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        OfferStatusChip(status: offer.status),
      ],
    );
  }

  Widget _buildDiscountInfo(
    BuildContext context,
    WidgetRef ref,
    Offer offer,
    AsyncValue jobAsync,
  ) {
    final job = jobAsync.valueOrNull;
    final campaignId = (job != null)
        ? (job as dynamic).campaignId as String?
        : null;

    // Priority: campaign > loyalty > SRV transfer
    if (campaignId != null) {
      final campaignAsync = ref.watch(campaignDetailProvider(campaignId));
      return campaignAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const SizedBox.shrink(),
        data: (campaign) {
          if (campaign == null) return const SizedBox.shrink();
          return _buildCampaignDiscountCard(context, campaign);
        },
      );
    }

    // Check loyalty reward
    final loyaltyAsync = ref.watch(
      loyaltyForProviderProvider(offer.providerId),
    );
    return loyaltyAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (loyalty) {
        if (loyalty != null && loyalty.rewardAvailable) {
          return _buildLoyaltyRewardCard(context, ref, loyalty, offer);
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCampaignDiscountCard(BuildContext context, Campaign campaign) {
    return JobDetailSection(
      icon: Icons.campaign_rounded,
      title: context.l10n.campaignDiscountTitle,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.discount_rounded,
                color: AppColors.secondary,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      campaign.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      context.l10n.discountAppliedInfo(
                        campaign.discountRate.toStringAsFixed(0),
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoyaltyRewardCard(
    BuildContext context,
    WidgetRef ref,
    dynamic loyalty,
    Offer offer,
  ) {
    final completedCount = loyalty.completedCount ?? 5;
    return JobDetailSection(
      icon: Icons.star_rounded,
      title: context.l10n.loyaltyDiscountTitle,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.stars_rounded,
                    color: AppColors.warning,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      context.l10n.loyaltyRewardAvailable,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.loyaltyRewardDescription(completedCount),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                height: 38,
                child: OutlinedButton.icon(
                  onPressed: () => _applyLoyaltyReward(context, ref, offer),
                  icon: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                  ),
                  label: Text(
                    context.l10n.useLoyaltyDiscount,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.warning,
                    side: const BorderSide(color: AppColors.warning),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _applyLoyaltyReward(
    BuildContext context,
    WidgetRef ref,
    Offer offer,
  ) async {
    final result = await ref
        .read(srvPointsActionControllerProvider.notifier)
        .applyLoyaltyReward(offerId: offer.id);

    if (!context.mounted) return;

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.loyaltyApplied),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      ref.invalidate(loyaltyForProviderProvider(offer.providerId));
    } else {
      final error = ref.read(srvPointsActionControllerProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
