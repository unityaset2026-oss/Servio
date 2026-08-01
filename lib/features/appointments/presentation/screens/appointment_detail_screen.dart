import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/phone_call_tile.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../jobs/presentation/controllers/job_providers.dart';
import '../../../jobs/presentation/controllers/provider_available_jobs_controller.dart';
import '../../../offers/presentation/controllers/offer_providers.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../reviews/domain/review.dart';
import '../../../reviews/domain/review_create_args.dart';
import '../../../reviews/presentation/controllers/review_providers.dart';
import '../../domain/appointment.dart';
import '../../domain/appointment_access_policy.dart';
import '../../domain/appointment_status.dart';
import '../controllers/appointment_detail_controller.dart';
import '../controllers/appointment_providers.dart';

class AppointmentDetailScreen extends ConsumerStatefulWidget {
  const AppointmentDetailScreen({super.key, required this.appointment});

  final Appointment appointment;

  @override
  ConsumerState<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState
    extends ConsumerState<AppointmentDetailScreen> {
  late Appointment _current;

  @override
  void initState() {
    super.initState();
    _current = widget.appointment;
  }

  Future<void> _updateStatus(AppointmentStatus status) async {
    final l10n = context.l10n;
    final updated = await ref
        .read(appointmentDetailControllerProvider.notifier)
        .updateStatus(_current.id, status);

    if (updated != null && mounted) {
      setState(() => _current = updated);
      ref.invalidate(appointmentControllerProvider);
      // Invalidate profile views so stats (totalJobs, avgRating etc.)
      // reflect the status change without requiring app restart.
      ref.invalidate(profileViewProvider(_current.customerId));
      final authUserId = ref.read(authControllerProvider).session?.user.id;
      if (authUserId != null) {
        ref.invalidate(profileViewProvider(authUserId));
      }
      // Backend RPC also mutates jobs.status on appointment transitions,
      // so invalidate all job and offer providers to prevent stale state.
      ref.invalidate(jobControllerProvider);
      ref.invalidate(jobByIdProvider(_current.jobId));
      ref.invalidate(providerAvailableJobsControllerProvider);
      ref.invalidate(offerControllerProvider);
      ref.invalidate(providerOfferForJobProvider(_current.jobId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.appointmentStatusUpdated(_statusLabel(status))),
        ),
      );
      if (AppointmentAccessPolicy.isTerminal(status) &&
          status != AppointmentStatus.completed) {
        context.pop(true);
      }
    } else if (mounted) {
      final failure = ref.read(appointmentDetailControllerProvider).failure;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure?.message ?? l10n.appointmentStatusUpdateFail),
        ),
      );
    }
  }

  Future<void> _confirmCancel() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.cancelAppointmentTitle),
        content: Text(l10n.cancelAppointmentConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.cancelAppointmentButton),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _updateStatus(AppointmentStatus.cancelled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profileState = ref.watch(profileSetupControllerProvider);
    final isProvider = profileState.selectedRole == UserRole.provider;
    final state = ref.watch(appointmentDetailControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.appointmentDetailTitle),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusHeader(l10n),
            const SizedBox(height: AppSpacing.lg),
            _buildContactSection(l10n, isProvider: isProvider),
            const SizedBox(height: AppSpacing.xl),
            _buildSection(
              title: l10n.timeSection,
              icon: Icons.access_time_rounded,
              content: DateFormat(
                'd MMMM yyyy, EEEE, HH:mm',
                'tr',
              ).format(_current.scheduledAt),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSection(
              title: l10n.locationSectionShort,
              icon: Icons.location_on_outlined,
              content: _current.address ?? l10n.addressNotSpecified,
            ),
            if (_current.note != null && _current.note!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              _buildSection(
                title: l10n.customerNote,
                icon: Icons.note_outlined,
                content: _current.note!,
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            if (isProvider)
              _buildProviderActions(state, l10n)
            else
              _buildCustomerActions(state, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: _statusColor(_current.status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Icon(
            _statusIcon(_current.status),
            color: _statusColor(_current.status),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appointmentStatusSection,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                _statusLabel(_current.status),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _statusColor(_current.status),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required String content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Padding(
          padding: const EdgeInsets.only(left: 26),
          child: Text(
            content,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
        ),
      ],
    );
  }

  Widget _buildContactSection(
    AppLocalizations l10n, {
    required bool isProvider,
  }) {
    if (isProvider) {
      final customerProfile = ref.watch(
        profileViewProvider(_current.customerId),
      );
      return _buildContactCard(
        title: l10n.customerContact,
        loading: customerProfile.isLoading,
        phone: customerProfile.valueOrNull?.profile?.phone,
        emptyText: l10n.customerPhoneNotFound,
        onTap: () => context.push(
          RoutePaths.customerPublicProfile,
          extra: _current.customerId,
        ),
      );
    }

    final providerProfile = ref.watch(
      providerProfileByIdProvider(_current.providerId),
    );
    final profileId = providerProfile.valueOrNull?.profileId;
    final profileView = profileId == null
        ? null
        : ref.watch(profileViewProvider(profileId));

    return _buildContactCard(
      title: l10n.providerContact,
      loading: providerProfile.isLoading || (profileView?.isLoading ?? false),
      phone: profileView?.valueOrNull?.profile?.phone,
      emptyText: l10n.providerPhoneNotFound,
    );
  }

  Widget _buildContactCard({
    required String title,
    required bool loading,
    required String? phone,
    required String emptyText,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.phone_rounded, size: 18, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (loading)
          const Padding(
            padding: EdgeInsets.only(left: 26),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(left: 26),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: phone != null && phone.trim().isNotEmpty
                          ? PhoneCallTile(phone: phone, label: title)
                          : Text(
                              emptyText,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textMuted,
                              ),
                            ),
                    ),
                    if (onTap != null)
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textMuted,
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProviderActions(
    AppointmentDetailState state,
    AppLocalizations l10n,
  ) {
    if (AppointmentAccessPolicy.isTerminal(_current.status)) {
      if (_current.status == AppointmentStatus.completed) {
        return _buildReviewButton(ReviewTargetType.customer, l10n);
      }
      return const SizedBox.shrink();
    }

    final canMarkEnRoute = AppointmentAccessPolicy.canMarkEnRoute(
      _current.status,
      UserRole.provider,
    );
    final canStart =
        AppointmentAccessPolicy.canStartAppointment(
          _current.status,
          UserRole.provider,
        ) &&
        _current.status == AppointmentStatus.providerEnRoute;
    final canComplete = AppointmentAccessPolicy.canCompleteAppointment(
      _current.status,
      UserRole.provider,
    );
    final canCancel = AppointmentAccessPolicy.canCancelAppointment(
      _current.status,
      UserRole.provider,
    );
    return Column(
      children: [
        if (canMarkEnRoute)
          _buildActionButton(
            label: l10n.onTheWay,
            onPressed: () => _updateStatus(AppointmentStatus.providerEnRoute),
            isPrimary: true,
            isLoading: state.isUpdating,
          ),
        if (canStart)
          _buildActionButton(
            label: l10n.workStarted,
            onPressed: () => _updateStatus(AppointmentStatus.inProgress),
            isPrimary: true,
            isLoading: state.isUpdating,
          ),
        if (canComplete)
          _buildActionButton(
            label: l10n.completeWork,
            onPressed: () => _updateStatus(AppointmentStatus.completed),
            isPrimary: true,
            isLoading: state.isUpdating,
          ),
        if (canCancel) ...[
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: state.isUpdating ? null : _confirmCancel,
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.cancelAppointmentAction),
          ),
        ],
      ],
    );
  }

  Widget _buildCustomerActions(
    AppointmentDetailState state,
    AppLocalizations l10n,
  ) {
    if (AppointmentAccessPolicy.isTerminal(_current.status)) {
      if (_current.status == AppointmentStatus.completed) {
        return _buildReviewButton(ReviewTargetType.provider, l10n);
      }
      return const SizedBox.shrink();
    }

    final canCancel = AppointmentAccessPolicy.canCancelAppointment(
      _current.status,
      UserRole.customer,
    );
    return Column(
      children: [
        Text(
          l10n.providerStatusUpdateNote,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        if (canCancel) ...[
          const SizedBox(height: AppSpacing.xl),
          _buildActionButton(
            label: l10n.cancelAppointmentAction,
            onPressed: _confirmCancel,
            isPrimary: false,
            isLoading: state.isUpdating,
            color: AppColors.error,
          ),
        ],
      ],
    );
  }

  Widget _buildReviewButton(
    ReviewTargetType targetType,
    AppLocalizations l10n,
  ) {
    final reviewerId = targetType == ReviewTargetType.provider
        ? _current.customerId
        : ref.watch(authControllerProvider).session?.user.id;
    if (reviewerId == null) {
      return const SizedBox.shrink();
    }

    final canReviewAsync = ref.watch(
      canReviewProvider((
        jobId: _current.jobId,
        userId: reviewerId,
        targetType: targetType,
      )),
    );
    final providerProfile = ref.watch(
      providerProfileByIdProvider(_current.providerId),
    );
    final customerProfile = ref.watch(profileViewProvider(_current.customerId));
    final provider = providerProfile.valueOrNull;
    final customer = customerProfile.valueOrNull?.profile;
    final revieweeId = targetType == ReviewTargetType.provider
        ? provider?.profileId
        : _current.customerId;
    final revieweeName = targetType == ReviewTargetType.provider
        ? provider?.title ?? l10n.providerFallback
        : customer?.fullName ?? l10n.customerFallback;

    final canReview = canReviewAsync.valueOrNull ?? false;
    final alreadyReviewed = canReviewAsync.hasValue && !canReview;

    return Column(
      children: [
        if (alreadyReviewed)
          _buildAlreadyReviewed(l10n)
        else
          _buildReviewPrompt(
            canReview && revieweeId != null,
            canReviewAsync.isLoading ||
                (targetType == ReviewTargetType.provider &&
                    providerProfile.isLoading) ||
                (targetType == ReviewTargetType.customer &&
                    customerProfile.isLoading),
            ReviewCreateArgs(
              jobId: _current.jobId,
              reviewerId: reviewerId,
              revieweeId: revieweeId ?? '',
              targetType: targetType,
              revieweeName: revieweeName,
              providerId: _current.providerId,
              appointmentId: _current.id,
            ),
            l10n,
          ),
        const SizedBox(height: AppSpacing.xl),
        if (targetType == ReviewTargetType.provider) _buildSrvConfirmCta(l10n),
      ],
    );
  }

  Widget _buildAlreadyReviewed(AppLocalizations l10n) {
    return Column(
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 48,
          color: AppColors.tertiary,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.alreadyReviewed,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildReviewPrompt(
    bool canReview,
    bool isLoading,
    ReviewCreateArgs args,
    AppLocalizations l10n,
  ) {
    final isProviderReview = args.targetType == ReviewTargetType.provider;
    return Column(
      children: [
        const Icon(
          Icons.rate_review_outlined,
          size: 48,
          color: AppColors.tertiary,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          isProviderReview ? l10n.rateProviderPrompt : l10n.rateCustomerPrompt,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: AppColors.text),
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildActionButton(
          label: isProviderReview ? l10n.rateProvider : l10n.rateCustomer,
          onPressed: () {
            if (!canReview) return;
            context.push(RoutePaths.reviewCreate, extra: args);
          },
          isPrimary: true,
          isLoading: isLoading,
        ),
      ],
    );
  }

  Widget _buildSrvConfirmCta(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.stars_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                l10n.earnSrvPoints,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.earnSrvPointsDesc,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () => context.push(
                '/jobs/${_current.jobId}/confirm-completion',
                extra: _current.id,
              ),
              icon: const Icon(Icons.verified_rounded, size: 18),
              label: Text(
                l10n.verifyService,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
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
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback onPressed,
    bool isPrimary = false,
    bool isLoading = false,
    Color? color,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: isPrimary
          ? ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    )
                  : Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            )
          : OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: color != null ? BorderSide(color: color) : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: isLoading
                  ? CircularProgressIndicator(strokeWidth: 2, color: color)
                  : Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
    );
  }

  String _statusLabel(AppointmentStatus status) {
    final l10n = context.l10n;
    return switch (status) {
      AppointmentStatus.scheduled => l10n.plannedStatus,
      AppointmentStatus.providerEnRoute => l10n.enRouteStatus,
      AppointmentStatus.inProgress => l10n.inProgressStatus,
      AppointmentStatus.completed => l10n.completedStatus,
      AppointmentStatus.cancelled => l10n.cancelledStatus,
    };
  }

  Color _statusColor(AppointmentStatus status) {
    return switch (status) {
      AppointmentStatus.scheduled => AppColors.primary,
      AppointmentStatus.providerEnRoute => AppColors.secondary,
      AppointmentStatus.inProgress => AppColors.secondary,
      AppointmentStatus.completed => AppColors.tertiary,
      AppointmentStatus.cancelled => AppColors.error,
    };
  }

  IconData _statusIcon(AppointmentStatus status) {
    return switch (status) {
      AppointmentStatus.scheduled => Icons.event_note,
      AppointmentStatus.providerEnRoute => Icons.directions_car,
      AppointmentStatus.inProgress => Icons.running_with_errors,
      AppointmentStatus.completed => Icons.check_circle_outline,
      AppointmentStatus.cancelled => Icons.cancel_outlined,
    };
  }
}
