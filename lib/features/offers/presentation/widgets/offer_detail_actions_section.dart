import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../features/srv_points/presentation/controllers/srv_providers.dart';
import '../../../auth/domain/user_role.dart';
import '../../../chat/presentation/controllers/conversation_bootstrap_controller.dart';
import '../../../jobs/presentation/widgets/job_detail_section.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../../srv_points/domain/srv_discount_request.dart';
import '../../domain/offer.dart';
import '../../domain/offer_status.dart';

class OfferDetailActionsSection extends ConsumerStatefulWidget {
  const OfferDetailActionsSection({super.key, required this.offer});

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
        if (!isProvider) _buildSrvDiscountSection(context),
        if (!isProvider) const SizedBox(height: AppSpacing.md),
        JobDetailSection(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'Mesajlaşma',
          children: [
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isOpening
                    ? null
                    : () => _handleMessageAction(context),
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

  Widget _buildSrvDiscountSection(BuildContext context) {
    final offer = widget.offer;
    final status = offer.status;

    final canRequest =
        status == OfferStatus.pending || status == OfferStatus.accepted;

    // Check if a higher-priority discount (loyalty) exists
    final loyaltyAsync = ref.watch(
      loyaltyForProviderProvider(offer.providerId),
    );
    final loyalty = loyaltyAsync.valueOrNull;
    final hasLoyaltyReward = loyalty != null && loyalty.rewardAvailable;

    // SRV discount is lowest priority - only show if no higher-priority discount
    if (hasLoyaltyReward) return const SizedBox.shrink();

    // Campaign check requires job data which isn't easily accessible here
    // The parent screen handles campaign display; if campaign discount card
    // is showing, SRV CTA should be hidden. We rely on parent to not render
    // this section when campaign applies.

    final walletAsync = ref.watch(customerWalletProvider);
    final discountRequestsAsync = ref.watch(incomingDiscountRequestsProvider);

    return JobDetailSection(
      icon: Icons.discount_rounded,
      title: 'SRV Puan ile İndirim',
      children: [
        discountRequestsAsync.when(
          loading: () => const SizedBox(
            height: 44,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (_, _) => _buildSrvDiscountCta(
            context,
            canRequest: canRequest,
            walletAvailable: walletAsync.valueOrNull?.availablePoints ?? 0,
          ),
          data: (requests) {
            final existingRequest = _findActiveRequest(requests);
            if (existingRequest != null) {
              return _buildStatusCard(existingRequest);
            }
            return _buildSrvDiscountCta(
              context,
              canRequest: canRequest,
              walletAvailable: walletAsync.valueOrNull?.availablePoints ?? 0,
            );
          },
        ),
      ],
    );
  }

  SrvDiscountRequest? _findActiveRequest(List<SrvDiscountRequest> requests) {
    final offer = widget.offer;
    return requests.cast<SrvDiscountRequest?>().firstWhere(
      (r) =>
          r != null &&
          (r.offerId == offer.id || r.jobId == offer.jobId) &&
          _isActiveDiscountRequest(r.status),
      orElse: () => null,
    );
  }

  bool _isActiveDiscountRequest(String status) {
    return status == 'pending' || status == 'accepted';
  }

  Widget _buildSrvDiscountCta(
    BuildContext context, {
    required bool canRequest,
    required int walletAvailable,
  }) {
    final hasBalance = walletAvailable >= 40;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          canRequest && hasBalance
              ? '40 SRV puanınızla bu hizmetten %10 indirim talep edebilirsiniz.'
              : !canRequest
              ? 'Bu teklif için indirim talebi şu anda yapılamaz.'
              : 'İndirim talebi için 40 SRV puan gerekiyor. Bakiyeniz: $walletAvailable SRV',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton.icon(
            onPressed: canRequest && hasBalance
                ? () => context.push('/offers/${widget.offer.id}/srv-discount')
                : null,
            icon: const Icon(Icons.stars_rounded, size: 18),
            label: Text(
              hasBalance
                  ? 'SRV ile İndirim Talep Et'
                  : 'Yetersiz Bakiye ($walletAvailable SRV)',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              disabledForegroundColor: AppColors.textMuted,
              side: BorderSide(
                color: canRequest && hasBalance
                    ? AppColors.primary
                    : AppColors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard(SrvDiscountRequest request) {
    final statusColor = _statusColor(request.status);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  _statusLabel(request.status),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${request.pointsAmount} SRV',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '%${request.discountRate.toInt()} indirim talebi',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'pending' => AppColors.warning,
      'accepted' => AppColors.tertiary,
      'rejected' => AppColors.error,
      'released' => AppColors.primary,
      'refunded' => AppColors.textMuted,
      _ => AppColors.textMuted,
    };
  }

  String _statusLabel(String status) {
    return switch (status) {
      'pending' => 'Beklemede',
      'accepted' => 'Kabul Edildi',
      'rejected' => 'Reddedildi',
      'released' => 'Hizmet tamamlanınca aktarılacak',
      'refunded' => 'İade edildi',
      _ => status,
    };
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
