import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/offer.dart';
import '../../domain/offer_provider_info.dart';
import '../../domain/offer_status.dart';
import 'offer_status_chip.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.offer,
    this.onAccept,
    this.onReject,
    this.onTap,
    this.isAccepting = false,
    this.isRejecting = false,
    this.activeOfferId,
  });

  final Offer offer;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onTap;
  final bool isAccepting;
  final bool isRejecting;
  final String? activeOfferId;

  @override
  Widget build(BuildContext context) {
    final isProcessing = activeOfferId == offer.id;
    final isAccepted = offer.status == OfferStatus.accepted;

    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');
    final dateFormat = DateFormat('d MMM yyyy', context.l10n.localeName);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isAccepted
              ? AppColors.success.withValues(alpha: 0.2)
              : AppColors.border.withValues(alpha: 0.5),
          width: isAccepted ? 1.5 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (offer.job != null)
                              Text(
                                offer.job!.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text,
                                  letterSpacing: -0.3,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            if (offer.job?.city != null) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${offer.job!.city}${offer.job!.district != null ? ' / ${offer.job!.district}' : ''}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      OfferStatusChip(status: offer.status),
                    ],
                  ),
                  if (offer.providerInfo != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    GestureDetector(
                      onTap: () {
                        if (offer.providerInfo!.providerId.isNotEmpty) {
                          context.push(
                            RoutePaths.providerPublicProfile,
                            extra: offer.providerInfo!.providerId,
                          );
                        }
                      },
                      child: _ProviderInfoRow(info: offer.providerInfo!),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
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
                              Text(
                                context.l10n.offerAmount,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                currencyFormat.format(offer.price),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (offer.estimatedDuration != null)
                          _DetailItem(
                            label: context.l10n.estimatedDuration,
                            value: offer.estimatedDuration!,
                            icon: Icons.timer_outlined,
                          ),
                      ],
                    ),
                  ),
                  if (offer.description != null &&
                      offer.description!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      offer.description!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            offer.createdAt != null
                                ? dateFormat.format(offer.createdAt!)
                                : '—',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      if (offer.status == OfferStatus.pending &&
                          (onAccept != null || onReject != null))
                        const SizedBox.shrink() // Actions will be here if needed
                      else
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                    ],
                  ),
                  if (offer.status == OfferStatus.pending &&
                      (onAccept != null || onReject != null))
                    _OfferActions(
                      isProcessing: isProcessing,
                      isAccepting: isAccepting,
                      isRejecting: isRejecting,
                      onAccept: onAccept,
                      onReject: onReject,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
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
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OfferActions extends StatelessWidget {
  const _OfferActions({
    required this.isProcessing,
    required this.isAccepting,
    required this.isRejecting,
    this.onAccept,
    this.onReject,
  });

  final bool isProcessing;
  final bool isAccepting;
  final bool isRejecting;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isProcessing ? null : onReject,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: isRejecting && isProcessing
                    ? const _ButtonLoading()
                    : Text(
                        context.l10n.rejectButton,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ElevatedButton(
                onPressed: isProcessing ? null : onAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: isAccepting && isProcessing
                    ? const _ButtonLoading(color: Colors.white)
                    : Text(
                        context.l10n.acceptButton,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ButtonLoading extends StatelessWidget {
  const _ButtonLoading({this.color});
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );
  }
}

class _ProviderInfoRow extends StatelessWidget {
  const _ProviderInfoRow({required this.info});

  final OfferProviderInfo info;

  @override
  Widget build(BuildContext context) {
    final name = info.fullName ?? info.title;
    final location = [
      if (info.district != null && info.district!.isNotEmpty) info.district!,
      if (info.city != null && info.city!.isNotEmpty) info.city!,
    ].join(', ');

    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          backgroundImage: info.avatarUrl != null
              ? NetworkImage(info.avatarUrl!)
              : null,
          child: info.avatarUrl == null
              ? const Icon(
                  Icons.person_rounded,
                  size: 18,
                  color: AppColors.primary,
                )
              : null,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (location.isNotEmpty)
                Text(
                  location,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        if (info.avgRating != null && info.avgRating! > 0) ...[
          const Icon(Icons.star_rounded, size: 16, color: AppColors.secondary),
          const SizedBox(width: 2),
          Text(
            info.avgRating!.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          Text(
            ' (${info.totalReviews ?? 0})',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
