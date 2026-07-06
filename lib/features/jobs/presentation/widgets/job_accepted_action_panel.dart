import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../appointments/domain/appointment_access_policy.dart';
import '../../../appointments/domain/appointment_status.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../chat/presentation/controllers/conversation_bootstrap_controller.dart';
import '../../../offers/domain/offer.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../reviews/domain/review.dart';
import '../../../reviews/domain/review_create_args.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../domain/job.dart';
import '../controllers/post_acceptance_controller.dart';
import '../../../../shared/widgets/phone_call_tile.dart';

class JobAcceptedActionPanel extends ConsumerWidget {
  const JobAcceptedActionPanel({
    super.key,
    required this.job,
    required this.offers,
  });

  final Job job;
  final List<dynamic> offers; // Can be List<Offer>

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final acceptedOffer = _acceptedOffer;
    final providerArg = (job.id, acceptedOffer);
    final state = ref.watch(postAcceptanceControllerProvider(providerArg));
    final profileState = ref.watch(profileSetupControllerProvider);
    final isCustomer = profileState.selectedRole == UserRole.customer;

    if (state.acceptedOffer == null) return const SizedBox.shrink();

    final providerPhone = state.acceptedOffer!.providerInfo?.phone;
    final showProviderPhone =
        isCustomer && providerPhone != null && providerPhone.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                isCustomer ? l10n.offerAcceptedPanel : l10n.offerYourAccepted,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _buildInfoRow(
            context,
            l10n.acceptedAmount,
            NumberFormat.currency(
              locale: 'tr_TR',
              symbol: '₺',
            ).format(state.acceptedOffer!.price),
          ),
          _buildInfoRow(
            context,
            l10n.appointmentSection,
            state.appointment == null
                ? l10n.notPlanned
                : _formatAppointmentStatus(state.appointment!.status, l10n),
            valueColor: state.appointment == null
                ? AppColors.error
                : AppColors.tertiary,
          ),
          if (state.appointment != null)
            _buildInfoRow(
              context,
              l10n.appointmentDate,
              DateFormat(
                'd MMMM yyyy, HH:mm',
                'tr',
              ).format(state.appointment!.scheduledAt),
            ),
          if (showProviderPhone) ...[
            const SizedBox(height: AppSpacing.md),
            PhoneCallTile(phone: providerPhone, label: l10n.providerContactShort),
          ],
          // Faz 5: Odeme alani buraya eklenecek
          const SizedBox(height: AppSpacing.lg),
          if (isCustomer)
            _buildCustomerActions(context, ref, state, l10n)
          else
            _buildProviderActions(context, ref, state, l10n),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerActions(
    BuildContext context,
    WidgetRef ref,
    PostAcceptanceState state,
    dynamic l10n,
  ) {
    final canSchedule = AppointmentAccessPolicy.canScheduleAppointment(
      state.acceptedOffer,
    );

    final hasActiveAppointment =
        state.appointment != null &&
        !AppointmentAccessPolicy.isTerminal(state.appointment!.status);

    final isJobCompleted =
        state.appointment?.status == AppointmentStatus.completed;

    return Column(
      children: [
        if (isJobCompleted) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              l10n.jobCompletedMessage,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
          _buildCustomerReviewButton(context, ref, state, l10n),
          const SizedBox(height: AppSpacing.sm),
          _buildAppointmentDetailButton(context, ref, state, l10n),
          const SizedBox(height: AppSpacing.sm),
          _buildActionButton(
            context,
            l10n.newJobButton,
            Icons.add_circle_outline_rounded,
            onPressed: () => context.go(RoutePaths.jobCreate),
            isPrimary: true,
          ),
        ] else if (!hasActiveAppointment && canSchedule) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              l10n.offerAcceptedMessage,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
          _buildActionButton(
            context,
            l10n.planAppointmentButton,
            Icons.calendar_today_outlined,
            onPressed: () => _openAppointmentCreate(context, ref, state),
            isPrimary: true,
          ),
        ] else if (hasActiveAppointment)
          _buildActionButton(
            context,
            l10n.appointmentDetailButton,
            Icons.event_available_outlined,
            onPressed: () async {
              await context.push(
                RoutePaths.appointmentDetail,
                extra: state.appointment,
              );
              if (context.mounted) {
                await ref
                    .read(
                      postAcceptanceControllerProvider((
                        job.id,
                        state.acceptedOffer,
                      )).notifier,
                    )
                    .refresh();
              }
            },
          ),
        const SizedBox(height: AppSpacing.sm),
        _buildActionButton(
          context,
          l10n.messageProvider,
          Icons.chat_bubble_outline_rounded,
          onPressed: () => _handleMessageAction(context, ref, state, l10n),
        ),
      ],
    );
  }

  Offer? get _acceptedOffer {
    for (final offer in offers.whereType<Offer>()) {
      if (offer.status.name == 'accepted') return offer;
    }
    return null;
  }

  Widget _buildProviderActions(
    BuildContext context,
    WidgetRef ref,
    PostAcceptanceState state,
    dynamic l10n,
  ) {
    final hasActiveAppointment =
        state.appointment != null &&
        !AppointmentAccessPolicy.isTerminal(state.appointment!.status);
    final isJobCompleted =
        state.appointment?.status == AppointmentStatus.completed;

    return Column(
      children: [
        if (isJobCompleted) ...[
          Text(
            l10n.jobCompletedProviderMsg,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          _buildProviderReviewButton(context, ref, state, l10n),
          const SizedBox(height: AppSpacing.sm),
          _buildAppointmentDetailButton(context, ref, state, l10n),
          const SizedBox(height: AppSpacing.sm),
        ],
        _buildActionButton(
          context,
          l10n.messageCustomer,
          Icons.chat_bubble_outline_rounded,
          onPressed: () => _handleMessageAction(context, ref, state, l10n),
          isPrimary: true,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (hasActiveAppointment) ...[
          _buildAppointmentDetailButton(context, ref, state, l10n),
        ] else if (state.appointment == null)
          Text(
            l10n.waitingCustomerPlanning,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }

  Widget _buildCustomerReviewButton(
    BuildContext context,
    WidgetRef ref,
    PostAcceptanceState state,
    dynamic l10n,
  ) {
    final providerProfile = ref.watch(
      providerProfileByIdProvider(state.acceptedOffer!.providerId),
    );
    final provider = providerProfile.valueOrNull;

    return _buildActionButton(
      context,
      l10n.rateProviderButton,
      Icons.rate_review_outlined,
      onPressed: provider == null
          ? () {}
          : () {
              context.push(
                RoutePaths.reviewCreate,
                extra: ReviewCreateArgs(
                  jobId: job.id,
                  reviewerId: job.customerId,
                  revieweeId: provider.profileId,
                  targetType: ReviewTargetType.provider,
                  revieweeName:
                      state.acceptedOffer!.providerInfo?.fullName ??
                      provider.title,
                  providerId: state.acceptedOffer!.providerId,
                ),
              );
            },
      isPrimary: true,
    );
  }

  Widget _buildAppointmentDetailButton(
    BuildContext context,
    WidgetRef ref,
    PostAcceptanceState state,
    dynamic l10n,
  ) {
    final appointment = state.appointment;
    if (appointment == null) return const SizedBox.shrink();

    return _buildActionButton(
      context,
      l10n.appointmentDetailButton,
      Icons.event_available_outlined,
      onPressed: () async {
        await context.push(RoutePaths.appointmentDetail, extra: appointment);
        if (context.mounted) {
          await ref
              .read(
                postAcceptanceControllerProvider((
                  job.id,
                  state.acceptedOffer,
                )).notifier,
              )
              .refresh();
        }
      },
    );
  }

  Widget _buildProviderReviewButton(
    BuildContext context,
    WidgetRef ref,
    PostAcceptanceState state,
    dynamic l10n,
  ) {
    final reviewerId = ref.watch(authControllerProvider).session?.user.id;

    return _buildActionButton(
      context,
      l10n.rateCustomerButton,
      Icons.rate_review_outlined,
      onPressed: reviewerId == null
          ? () {}
          : () {
              context.push(
                RoutePaths.reviewCreate,
                extra: ReviewCreateArgs(
                  jobId: job.id,
                  reviewerId: reviewerId,
                  revieweeId: job.customerId,
                  targetType: ReviewTargetType.customer,
                  revieweeName: l10n.customerName,
                  providerId: state.acceptedOffer!.providerId,
                ),
              );
            },
      isPrimary: true,
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon, {
    required VoidCallback onPressed,
    bool isPrimary = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: isPrimary
          ? ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
    );
  }

  Future<void> _handleMessageAction(
    BuildContext context,
    WidgetRef ref,
    PostAcceptanceState state,
    dynamic l10n,
  ) async {
    final bootstrap = ref.read(
      conversationBootstrapControllerProvider.notifier,
    );
    final conversation = await bootstrap.openConversation(
      jobId: job.id,
      providerId: state.acceptedOffer!.providerId,
    );

    if (conversation != null && context.mounted) {
      context.push(RoutePaths.chatDetail, extra: conversation.id);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.messagingFailed)),
      );
    }
  }

  Future<void> _openAppointmentCreate(
    BuildContext context,
    WidgetRef ref,
    PostAcceptanceState state,
  ) async {
    final created = await context.push<bool>(
      RoutePaths.appointmentCreate,
      extra: (job, state.acceptedOffer!),
    );

    if (created == true && context.mounted) {
      await ref
          .read(
            postAcceptanceControllerProvider((
              job.id,
              state.acceptedOffer,
            )).notifier,
          )
          .refresh();
    }
  }

  String _formatAppointmentStatus(AppointmentStatus status, dynamic l10n) {
    return switch (status) {
      AppointmentStatus.scheduled => l10n.plannedStatus,
      AppointmentStatus.providerEnRoute => l10n.enRouteStatus,
      AppointmentStatus.inProgress => l10n.inProgressStatus,
      AppointmentStatus.completed => l10n.completedStatus,
      AppointmentStatus.cancelled => l10n.cancelledStatus,
    };
  }
}
