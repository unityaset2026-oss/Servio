import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../features/offers/presentation/widgets/offer_status_chip.dart';
import '../../../../features/profile/domain/provider_verification_status.dart';
import '../../../../features/profile/presentation/controllers/profile_setup_controller.dart';
import '../../../offers/presentation/controllers/offer_providers.dart';
import '../../domain/job.dart';

/// Bottom action bar shown to providers on pending/offered jobs.
class JobDetailProviderBar extends ConsumerWidget {
  const JobDetailProviderBar({super.key, required this.job});

  final Job job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileSetupControllerProvider);
    final providerOfferAsync = ref.watch(providerOfferForJobProvider(job.id));

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: providerOfferAsync.when(
          data: (offer) {
            if (offer != null) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Teklifiniz:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  OfferStatusChip(status: offer.status),
                ],
              );
            }

            final isApproved =
                profileState.providerVerificationStatus ==
                ProviderVerificationStatus.approved;

            return SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: !isApproved
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Teklif verebilmek için başvurunuzun onaylanması '
                              'gerekiyor.',
                            ),
                          ),
                        );
                      }
                    : () async {
                        final created = await context.push<bool>(
                          RoutePaths.offerCreate,
                          extra: job,
                        );
                        if (created == true) {
                          ref.invalidate(providerOfferForJobProvider(job.id));
                        }
                      },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                child: const Text(
                  'Teklif Ver',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            );
          },
          loading: () =>
              const Center(heightFactor: 1, child: CircularProgressIndicator()),
          error: (e, _) => const Text('Teklif durumu yüklenemedi.'),
        ),
      ),
    );
  }
}
