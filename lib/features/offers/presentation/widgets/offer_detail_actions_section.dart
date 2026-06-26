import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/domain/user_role.dart';
import '../../../chat/presentation/controllers/conversation_bootstrap_controller.dart';
import '../../../jobs/presentation/widgets/job_detail_section.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../domain/offer.dart';

class OfferDetailActionsSection extends ConsumerStatefulWidget {
  const OfferDetailActionsSection({
    super.key,
    required this.offer,
  });

  final Offer offer;

  @override
  ConsumerState<OfferDetailActionsSection> createState() =>
      _OfferDetailActionsSectionState();
}

class _OfferDetailActionsSectionState
    extends ConsumerState<OfferDetailActionsSection> {
  bool _isOpening = false;

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileSetupControllerProvider);
    final isProvider = profileState.selectedRole == UserRole.provider;
    final label = isProvider ? 'Müşteriye Mesaj At' : 'Ustaya Mesaj At';

    return Column(
      children: [
        // SRV Discount CTA for customers
        if (!isProvider) _buildSrvDiscountCta(context),
        if (!isProvider) const SizedBox(height: AppSpacing.md),
        JobDetailSection(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'Mesajlaşma',
          children: [
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed:
                    _isOpening ? null : () => _handleMessageAction(context),
                icon: _isOpening
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                label: Text(
                  _isOpening ? 'Açılıyor...' : label,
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
      ],
    );
  }

  Widget _buildSrvDiscountCta(BuildContext context) {
    return JobDetailSection(
      icon: Icons.discount_rounded,
      title: 'SRV Puan ile İndirim',
      children: [
        const Text(
          '40 SRV puanınızla bu hizmetten %10 indirim talep edebilirsiniz.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton.icon(
            onPressed: () => context.push(
              '/offers/${widget.offer.id}/srv-discount',
            ),
            icon: const Icon(Icons.stars_rounded, size: 18),
            label: const Text(
              'SRV ile İndirim Talep Et',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleMessageAction(BuildContext context) async {
    setState(() => _isOpening = true);

    final bootstrap = ref.read(
      conversationBootstrapControllerProvider.notifier,
    );
    final conversation = await bootstrap.openConversation(
      jobId: widget.offer.jobId,
      providerId: widget.offer.providerId,
    );

    if (mounted) setState(() => _isOpening = false);

    if (conversation != null && context.mounted) {
      context.push(RoutePaths.chatDetail, extra: conversation.id);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mesajlaşma başlatılamadı.')),
      );
    }
  }
}
