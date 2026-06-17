import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../../appointments/domain/appointment_status.dart';
import '../../../auth/domain/user_role.dart';
import '../../../jobs/domain/job.dart';
import '../../../jobs/presentation/controllers/job_providers.dart';
import '../../../jobs/presentation/controllers/post_acceptance_controller.dart';
import '../../../jobs/presentation/widgets/job_detail_section.dart';
import '../../../jobs/presentation/widgets/job_detail_info_row.dart';
import '../../../payments/domain/transaction_status.dart';
import '../../../profile/domain/profile.dart';
import '../../../profile/domain/provider_profile.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../profile/presentation/widgets/profile_tab_helpers.dart';
import '../../domain/offer.dart';
import '../../domain/offer_status.dart';
import '../widgets/offer_status_chip.dart';

class OfferDetailScreen extends ConsumerWidget {
  const OfferDetailScreen({super.key, required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');
    final dateFormat = DateFormat('d MMMM yyyy, HH:mm', 'tr');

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
        title: const Text('Teklif Detayı'),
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
              _buildStatusHeader(offer),
              const SizedBox(height: AppSpacing.lg),

              // Profile Section (Customer for Provider, Provider for Customer)
              _buildMainProfileSection(
                context,
                ref,
                jobAsync: jobAsync,
                offer: offer,
                postAcceptanceState: postAcceptanceState,
                providerProfileByIdAsync: providerProfileByIdAsync,
                isUserProvider: isUserProvider,
              ),

              const SizedBox(height: AppSpacing.md),

              // Appointment Section (if accepted)
              if (isAccepted && postAcceptanceState != null) ...[
                if (postAcceptanceState.isLoading)
                  const _SectionLoading()
                else ...[
                  _buildAppointmentSection(context, ref, postAcceptanceState),
                  const SizedBox(height: AppSpacing.md),
                  _buildPaymentSection(context, postAcceptanceState),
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
                        const Text(
                          'Teklif Bilgileri',
                          style: TextStyle(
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
                                const Text(
                                  'Teklif Tutarı',
                                  style: TextStyle(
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
                            child: _OfferDetailStat(
                              icon: Icons.timer_outlined,
                              label: 'Tahmini Süre',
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
                          child: _OfferDetailStat(
                            icon: Icons.calendar_today_outlined,
                            label: 'Teklif Tarihi',
                            value: offer.createdAt != null
                                ? dateFormat.format(offer.createdAt!)
                                : '—',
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
                  title: 'Açıklama',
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
                        title: 'İlgili Talep',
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
                              child: const Text(
                                'Talep Detaylarını Gör',
                                style: TextStyle(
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

  Widget _buildStatusHeader(Offer offer) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Teklif Durumu',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        OfferStatusChip(status: offer.status),
      ],
    );
  }

  Widget _buildMainProfileSection(
    BuildContext context,
    WidgetRef ref, {
    required AsyncValue<Job?> jobAsync,
    required Offer offer,
    required PostAcceptanceState? postAcceptanceState,
    required AsyncValue<dynamic>? providerProfileByIdAsync,
    required bool isUserProvider,
  }) {
    if (isUserProvider) {
      // Logic for Provider: Show Customer Info
      final customerProfile = offer.customerProfile;
      if (customerProfile != null) {
        return _buildProfileSection(
          context,
          title: 'Müşteri',
          icon: Icons.account_circle_outlined,
          profile: customerProfile,
        );
      }

      final customerId =
          jobAsync.valueOrNull?.customerId ??
          postAcceptanceState?.appointment?.customerId;

      if (customerId == null) {
        if (jobAsync.isLoading || (postAcceptanceState?.isLoading ?? false)) {
          return const _SectionLoading();
        }
        return const JobDetailSection(
          icon: Icons.person_off_rounded,
          title: 'Müşteri',
          children: [
            Text(
              'Müşteri bilgisi henüz yüklenmedi.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
        );
      }

      final customerProfileAsync = ref.watch(profileViewProvider(customerId));
      return customerProfileAsync.when(
        data: (view) => _buildProfileSection(
          context,
          title: 'Müşteri',
          icon: Icons.account_circle_outlined,
          profile: view.profile,
        ),
        loading: () => const _SectionLoading(),
        error: (err, _) => JobDetailSection(
          icon: Icons.error_outline_rounded,
          title: 'Müşteri',
          children: [
            Text(
              'Profil yüklenemedi: $err',
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ],
        ),
      );
    } else {
      // Logic for Customer: Show Provider Info
      return providerProfileByIdAsync?.when(
            data: (providerProfile) {
              if (providerProfile == null) return const SizedBox.shrink();
              final profileView = ref.watch(
                profileViewProvider(providerProfile.profileId),
              );
              return profileView.when(
                data: (view) => _buildProfileSection(
                  context,
                  title: 'Hizmet Veren',
                  icon: Icons.person_outline_rounded,
                  profile: view.profile,
                  providerProfile: view.providerProfile,
                ),
                loading: () => const _SectionLoading(),
                error: (_, _) => const SizedBox.shrink(),
              );
            },
            loading: () => const _SectionLoading(),
            error: (_, _) => const SizedBox.shrink(),
          ) ??
          const SizedBox.shrink();
    }
  }

  Widget _buildProfileSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Profile? profile,
    ProviderProfile? providerProfile,
  }) {
    if (profile == null) {
      return JobDetailSection(
        icon: icon,
        title: title,
        children: const [
          Text(
            'Profil bilgisi bulunamadı.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    return JobDetailSection(
      icon: icon,
      title: title,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: profile.avatarUrl != null
                  ? AppCachedImage(
                      imageUrl: profile.avatarUrl,
                      width: 40,
                      height: 40,
                      borderRadius: BorderRadius.circular(20),
                      fit: BoxFit.cover,
                    )
                  : Center(
                      child: Text(
                        getInitials(profile.fullName),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.fullName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  if (profile.city != null)
                    Text(
                      '${profile.city}${profile.district != null ? ' / ${profile.district}' : ''}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            if (providerProfile != null) ...[
              const Icon(Icons.star_rounded, color: Colors.orange, size: 18),
              const SizedBox(width: 4),
              Text(
                providerProfile.avgRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildAppointmentSection(
    BuildContext context,
    WidgetRef ref,
    PostAcceptanceState state,
  ) {
    if (state.appointment == null) {
      return JobDetailSection(
        icon: Icons.event_busy_rounded,
        title: 'Randevu Bilgisi',
        children: const [
          Text(
            'Müşteri henüz randevu planlamadı.',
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
      title: 'Randevu Bilgisi',
      children: [
        JobDetailInfoRow(
          'Tarih',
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
          'Durum',
          Text(
            _formatAppointmentStatus(appointment.status),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.tertiary,
            ),
          ),
        ),
        if (appointment.address != null)
          JobDetailInfoRow(
            'Adres',
            Text(appointment.address!, style: const TextStyle(fontSize: 14)),
          ),
        const SizedBox(height: AppSpacing.md),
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
                      postAcceptanceControllerProvider((offer.jobId, offer))
                          .notifier,
                    )
                    .refresh();
              }
            },
            icon: const Icon(Icons.event_available, size: 20),
            label: const Text(
              'Randevu Detayına Git',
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

  Widget _buildPaymentSection(BuildContext context, PostAcceptanceState state) {
    if (state.transaction == null) {
      return JobDetailSection(
        icon: Icons.payments_outlined,
        title: 'Ödeme Bilgisi',
        children: const [
          Text(
            'Henüz ödeme yapılmadı.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textMuted,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    final transaction = state.transaction!;
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    return JobDetailSection(
      icon: Icons.payments_rounded,
      title: 'Ödeme Bilgisi',
      children: [
        JobDetailInfoRow(
          'Ödenen Tutar',
          Text(
            currencyFormat.format(transaction.amount),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.tertiary,
            ),
          ),
        ),
        JobDetailInfoRow(
          'Ödeme Durumu',
          Text(
            _formatTransactionStatus(transaction.paymentStatus),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color:
                  transaction.paymentStatus == TransactionStatus.paid ||
                      transaction.paymentStatus == TransactionStatus.transferred
                  ? AppColors.success
                  : AppColors.warning,
            ),
          ),
        ),
      ],
    );
  }

  String _formatAppointmentStatus(AppointmentStatus status) {
    return switch (status) {
      AppointmentStatus.scheduled => 'Planlandı',
      AppointmentStatus.providerEnRoute => 'Yolda',
      AppointmentStatus.inProgress => 'Devam Ediyor',
      AppointmentStatus.completed => 'Tamamlandı',
      AppointmentStatus.cancelled => 'İptal Edildi',
    };
  }

  String _formatTransactionStatus(TransactionStatus status) {
    return switch (status) {
      TransactionStatus.pending => 'Beklemede',
      TransactionStatus.paid => 'Ödendi',
      TransactionStatus.transferred => 'Aktarıldı',
      TransactionStatus.refunded => 'İade Edildi',
      TransactionStatus.partiallyRefunded => 'Kısmen İade Edildi',
      TransactionStatus.failed => 'Başarısız',
    };
  }
}

class _SectionLoading extends StatelessWidget {
  const _SectionLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}

class _OfferDetailStat extends StatelessWidget {
  const _OfferDetailStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
