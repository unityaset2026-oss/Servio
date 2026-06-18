import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../features/offers/domain/offer.dart';
import '../../../../features/offers/presentation/controllers/offer_action_controller.dart';
import '../../../../features/offers/presentation/widgets/offer_card.dart';
import '../widgets/job_detail_section.dart';

/// Displays the offers list for a job (shown to the job owner).
class JobDetailOffersSection extends StatelessWidget {
  const JobDetailOffersSection({
    super.key,
    required this.isLoading,
    required this.offers,
    required this.actionState,
    required this.onAccept,
    required this.onReject,
  });

  final bool isLoading;
  final List<Offer>? offers;
  final OfferActionState actionState;
  final void Function(String offerId) onAccept;
  final void Function(String offerId) onReject;

  @override
  Widget build(BuildContext context) {
    return JobDetailSection(
      icon: Icons.receipt_long_rounded,
      title: 'Teklifler',
      children: [
        if (isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: CircularProgressIndicator(),
            ),
          )
        else if (offers == null || offers!.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              'Henüz teklif gelmedi.',
              style: TextStyle(color: AppColors.textMuted),
            ),
          )
        else
          ...offers!.map((offer) {
            return OfferCard(
              offer: offer,
              activeOfferId: actionState.activeOfferId,
              isAccepting: actionState.isAccepting,
              isRejecting: actionState.isRejecting,
              onAccept: () => onAccept(offer.id),
              onReject: () => onReject(offer.id),
            );
          }),
      ],
    );
  }
}
