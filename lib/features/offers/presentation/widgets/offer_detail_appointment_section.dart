import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../appointments/domain/appointment_status.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../jobs/presentation/controllers/post_acceptance_controller.dart';
import '../../../jobs/presentation/widgets/job_detail_info_row.dart';
import '../../../jobs/presentation/widgets/job_detail_section.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../reviews/domain/review.dart';
import '../../../reviews/domain/review_create_args.dart';
import '../../../reviews/presentation/controllers/review_providers.dart';
import '../../domain/offer.dart';
import 'offer_detail_helpers.dart';

class OfferDetailAppointmentSection extends ConsumerWidget {
  const OfferDetailAppointmentSection({
    super.key,
    required this.state,
    required this.offer,
    required this.isUserProvider,
  });

  final PostAcceptanceState state;
  final Offer offer;
  final bool isUserProvider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.appointment == null) {
      return JobDetailSection(
        icon: Icons.event_busy_rounded,
        title: context.l10n.appointmentSection,
        children: [
          Text(
            context.l10n.customerNotPlanned,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textMuted,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    final appointment = state.appointment!;
    final dateFormat = DateFormat('d MMMM yyyy, HH:mm', 'tr');

    return JobDetailSection(
      icon: Icons.calendar_today_rounded,
      title: context.l10n.appointmentSection,
      children: [
        JobDetailInfoRow(
          context.l10n.appointmentDate,
          Text(
            dateFormat.format(appointment.scheduledAt),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
        JobDetailInfoRow(
          context.l10n.statusLabel,
          Text(
            formatAppointmentStatus(appointment.status, context.l10n),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.tertiary,
            ),
          ),
        ),
        if (appointment.address != null)
          JobDetailInfoRow(
            context.l10n.addressLabel,
            Text(appointment.address!, style: const TextStyle(fontSize: 14)),
          ),
        const SizedBox(height: AppSpacing.md),
        if (appointment.status == AppointmentStatus.completed) ...[
          _buildReviewAction(context, ref),
          const SizedBox(height: AppSpacing.md),
        ],
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () async {
              await context.push(
                RoutePaths.appointmentDetail,
                extra: appointment,
              );
              if (context.mounted) {
                await ref
                    .read(
                      postAcceptanceControllerProvider((
                        offer.jobId,
                        offer,
                      )).notifier,
                    )
                    .refresh();
              }
            },
            icon: const Icon(Icons.event_available, size: 20),
            label: Text(
              context.l10n.goToAppointmentDetail,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewAction(BuildContext context, WidgetRef ref) {
    final appointment = state.appointment;
    final reviewerId = ref.watch(authControllerProvider).session?.user.id;

    if (appointment == null || reviewerId == null) {
      return const SizedBox.shrink();
    }

    final targetType = isUserProvider
        ? ReviewTargetType.customer
        : ReviewTargetType.provider;
    final canReviewAsync = ref.watch(
      canReviewProvider((
        jobId: appointment.jobId,
        userId: reviewerId,
        targetType: targetType,
      )),
    );
    final providerProfileAsync = isUserProvider
        ? null
        : ref.watch(providerProfileByIdProvider(appointment.providerId));

    final providerProfile = providerProfileAsync?.valueOrNull;
    final revieweeId = isUserProvider
        ? appointment.customerId
        : providerProfile?.profileId;
    final revieweeName = isUserProvider
        ? offer.customerProfile?.fullName ?? context.l10n.customerFallback
        : offer.providerInfo?.title ??
              providerProfile?.title ??
              context.l10n.providerFallback;
    final isLoading =
        canReviewAsync.isLoading || (providerProfileAsync?.isLoading ?? false);
    final canReview =
        canReviewAsync.valueOrNull == true && revieweeId != null && !isLoading;
    final alreadyReviewed = canReviewAsync.hasValue && !canReviewAsync.isLoading
        ? canReviewAsync.valueOrNull != true
        : false;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.tertiary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.tertiary.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                alreadyReviewed
                    ? Icons.check_circle_rounded
                    : Icons.rate_review_outlined,
                size: 20,
                color: AppColors.tertiary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  alreadyReviewed
                      ? context.l10n.reviewCompleted
                      : context.l10n.reviewTheJob,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            alreadyReviewed
                ? context.l10n.alreadyReviewedSubtitle
                : isUserProvider
                ? context.l10n.reviewCustomerPrompt
                : context.l10n.reviewProviderPrompt,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          if (!alreadyReviewed) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: canReview
                    ? () async {
                        final reviewed = await context.push<bool>(
                          RoutePaths.reviewCreate,
                          extra: ReviewCreateArgs(
                            jobId: appointment.jobId,
                            reviewerId: reviewerId,
                            revieweeId: revieweeId,
                            targetType: targetType,
                            revieweeName: revieweeName,
                            providerId: appointment.providerId,
                            appointmentId: appointment.id,
                          ),
                        );
                        if (reviewed == true) {
                          ref.invalidate(
                            canReviewProvider((
                              jobId: appointment.jobId,
                              userId: reviewerId,
                              targetType: targetType,
                            )),
                          );
                        }
                      }
                    : null,
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.star_rate_rounded, size: 18),
                label: Text(
                  isUserProvider
                      ? context.l10n.reviewCustomer
                      : context.l10n.reviewProvider,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.tertiary,
                  disabledForegroundColor: AppColors.textMuted,
                  side: const BorderSide(color: AppColors.tertiary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
