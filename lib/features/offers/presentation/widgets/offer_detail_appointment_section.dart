import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../jobs/presentation/controllers/post_acceptance_controller.dart';
import '../../../jobs/presentation/widgets/job_detail_info_row.dart';
import '../../../jobs/presentation/widgets/job_detail_section.dart';
import '../../domain/offer.dart';
import 'offer_detail_helpers.dart';

class OfferDetailAppointmentSection extends ConsumerWidget {
  const OfferDetailAppointmentSection({
    super.key,
    required this.state,
    required this.offer,
  });

  final PostAcceptanceState state;
  final Offer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.appointment == null) {
      return const JobDetailSection(
        icon: Icons.event_busy_rounded,
        title: 'Randevu Bilgisi',
        children: [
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
            formatAppointmentStatus(appointment.status),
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
}
