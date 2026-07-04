import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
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
          content: Text('Randevu durumu güncellendi: ${_statusLabel(status)}'),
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
          content: Text(
            failure?.message ??
                'Randevu durumu güncellenemedi. '
                    'Lütfen tekrar deneyin.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmCancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Randevuyu İptal Et'),
        content: const Text(
          'Randevuyu iptal etmek istediğinize emin misiniz? '
          'Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('İptal Et'),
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
    final profileState = ref.watch(profileSetupControllerProvider);
    final isProvider = profileState.selectedRole == UserRole.provider;
    final state = ref.watch(appointmentDetailControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Randevu Detayı'),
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
            _buildStatusHeader(),
            const SizedBox(height: AppSpacing.lg),
            _buildContactSection(isProvider: isProvider),
            const SizedBox(height: AppSpacing.xl),
            _buildSection(
              title: 'Zaman',
              icon: Icons.access_time_rounded,
              content: DateFormat(
                'd MMMM yyyy, EEEE, HH:mm',
                'tr',
              ).format(_current.scheduledAt),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSection(
              title: 'Konum',
              icon: Icons.location_on_outlined,
              content: _current.address ?? 'Adres belirtilmedi',
            ),
            if (_current.note != null && _current.note!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              _buildSection(
                title: 'Müşteri Notu',
                icon: Icons.note_outlined,
                content: _current.note!,
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            if (isProvider)
              _buildProviderActions(state)
            else
              _buildCustomerActions(state),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader() {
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
              const Text(
                'Randevu Durumu',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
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

  Widget _buildContactSection({required bool isProvider}) {
    if (isProvider) {
      final customerProfile = ref.watch(
        profileViewProvider(_current.customerId),
      );
      return _buildContactCard(
        title: 'Müşteri İletişimi',
        loading: customerProfile.isLoading,
        phone: customerProfile.valueOrNull?.profile?.phone,
        emptyText: 'Müşteri telefonu bulunamadı.',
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
      title: 'Usta İletişimi',
      loading: providerProfile.isLoading || (profileView?.isLoading ?? false),
      phone: profileView?.valueOrNull?.profile?.phone,
      emptyText: 'Usta telefonu bulunamadı.',
    );
  }

  Widget _buildContactCard({
    required String title,
    required bool loading,
    required String? phone,
    required String emptyText,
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
        else if (phone != null && phone.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 26),
            child: PhoneCallTile(phone: phone, label: title),
          )
        else
          Padding(
            padding: const EdgeInsets.only(left: 26),
            child: Text(
              emptyText,
              style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
            ),
          ),
      ],
    );
  }

  Widget _buildProviderActions(AppointmentDetailState state) {
    if (AppointmentAccessPolicy.isTerminal(_current.status)) {
      if (_current.status == AppointmentStatus.completed) {
        return _buildReviewButton(ReviewTargetType.customer);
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
            label: 'Yola Çıktım',
            onPressed: () => _updateStatus(AppointmentStatus.providerEnRoute),
            isPrimary: true,
            isLoading: state.isUpdating,
          ),
        if (canStart)
          _buildActionButton(
            label: 'İşe Başladı',
            onPressed: () => _updateStatus(AppointmentStatus.inProgress),
            isPrimary: true,
            isLoading: state.isUpdating,
          ),
        if (canComplete)
          _buildActionButton(
            label: 'İşi Tamamla',
            onPressed: () => _updateStatus(AppointmentStatus.completed),
            isPrimary: true,
            isLoading: state.isUpdating,
          ),
        if (canCancel) ...[
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: state.isUpdating ? null : _confirmCancel,
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Randevuyu İptal Et'),
          ),
        ],
      ],
    );
  }

  Widget _buildCustomerActions(AppointmentDetailState state) {
    if (AppointmentAccessPolicy.isTerminal(_current.status)) {
      if (_current.status == AppointmentStatus.completed) {
        return _buildReviewButton(ReviewTargetType.provider);
      }
      return const SizedBox.shrink();
    }

    final canCancel = AppointmentAccessPolicy.canCancelAppointment(
      _current.status,
      UserRole.customer,
    );
    return Column(
      children: [
        const Text(
          'Hizmet veren randevu durumunu güncellediğinde buradan takip edebilirsiniz.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        if (canCancel) ...[
          const SizedBox(height: AppSpacing.xl),
          _buildActionButton(
            label: 'Randevuyu İptal Et',
            onPressed: _confirmCancel,
            isPrimary: false,
            isLoading: state.isUpdating,
            color: AppColors.error,
          ),
        ],
      ],
    );
  }

  Widget _buildReviewButton(ReviewTargetType targetType) {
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
        ? provider?.title ?? 'Hizmet Veren'
        : customer?.fullName ?? 'Müşteri';

    final canReview = canReviewAsync.valueOrNull ?? false;
    final alreadyReviewed = canReviewAsync.hasValue && !canReview;

    return Column(
      children: [
        if (alreadyReviewed)
          _buildAlreadyReviewed()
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
            ),
          ),
        const SizedBox(height: AppSpacing.xl),
        _buildSrvConfirmCta(),
      ],
    );
  }

  Widget _buildAlreadyReviewed() {
    return const Column(
      children: [
        Icon(Icons.check_circle_rounded, size: 48, color: AppColors.tertiary),
        SizedBox(height: AppSpacing.md),
        Text(
          'Bu iş için değerlendirmenizi zaten yaptınız.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildReviewPrompt(
    bool canReview,
    bool isLoading,
    ReviewCreateArgs args,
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
          isProviderReview
              ? 'İş tamamlandı! Hizmet vereni değerlendirmek ister misiniz?'
              : 'İş tamamlandı! Müşteriyi değerlendirmek ister misiniz?',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: AppColors.text),
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildActionButton(
          label: isProviderReview
              ? 'Hizmet vereni değerlendir'
              : 'Müşteriyi değerlendir',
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

  Widget _buildSrvConfirmCta() {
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
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.stars_rounded, size: 20, color: AppColors.primary),
              SizedBox(width: AppSpacing.xs),
              Text(
                'SRV Puan Kazan',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Hizmeti doğrulayarak 10 SRV Puan kazanın.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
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
              label: const Text(
                'Hizmeti Doğrula',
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
    return switch (status) {
      AppointmentStatus.scheduled => 'Planlandı',
      AppointmentStatus.providerEnRoute => 'Yolda',
      AppointmentStatus.inProgress => 'Devam Ediyor',
      AppointmentStatus.completed => 'Tamamlandı',
      AppointmentStatus.cancelled => 'İptal Edildi',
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
