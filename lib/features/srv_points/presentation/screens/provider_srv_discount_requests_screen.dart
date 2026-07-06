import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/srv_action_controller.dart';
import '../controllers/srv_providers.dart';
import '../widgets/srv_widgets.dart';

class ProviderSrvDiscountRequestsScreen extends ConsumerWidget {
  const ProviderSrvDiscountRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final requestsAsync = ref.watch(providerIncomingTransfersProvider);
    final actionState = ref.watch(srvPointsActionControllerProvider);
    final dateFormat = DateFormat('d MMMM yyyy, HH:mm', 'tr');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.incomingSrvDiscounts),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: requestsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.error,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '$error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () =>
                    ref.invalidate(providerIncomingTransfersProvider),
                child: Text(l10n.tryAgainLabel),
              ),
            ],
          ),
        ),
        data: (requests) {
          if (requests.isEmpty) {
            return Center(
              child: SrvEmptyState(
                icon: Icons.inbox_outlined,
                text: l10n.noIncomingDiscounts,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(providerIncomingTransfersProvider);
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final request = requests[index];
                final isPending = request.status == 'pending';

                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    side: BorderSide(
                      color: isPending
                          ? AppColors.warning.withValues(alpha: 0.3)
                          : AppColors.border,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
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
                                color: _statusColor(
                                  request.status,
                                ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                              ),
                              child: Text(
                                _statusLabel(request.status, l10n),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _statusColor(request.status),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              dateFormat.format(
                                request.createdAt ?? DateTime.now(),
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline_rounded,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              l10n.customerPrefix(request.customerName ?? _shortId(request.customerId)),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Row(
                          children: [
                            const Icon(
                              Icons.work_outline_rounded,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              l10n.requestPrefix(request.jobTitle ?? _shortId(request.jobId)),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        if (request.offerPrice != null) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Row(
                            children: [
                              const Icon(
                                Icons.receipt_long_outlined,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: AppSpacing.xxs),
                              Text(
                                'Teklif: ${NumberFormat.currency(locale: 'tr_TR', symbol: '₺').format(request.offerPrice)}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.stars_rounded,
                                size: 18,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                '${request.pointsAmount} SRV = %${request.discountRate.toInt()} indirim',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isPending) ...[
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: actionState.isProcessing
                                      ? null
                                      : () => _handleRespond(
                                          ref, request.id, false,
                                        ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.error,
                                    side: const BorderSide(
                                      color: AppColors.error,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.md,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    l10n.rejectAction,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: actionState.isProcessing
                                      ? null
                                      : () => _handleRespond(
                                          ref, request.id, true,
                                        ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.tertiary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.md,
                                      ),
                                    ),
                                  ),
                                  child: actionState.isProcessing
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          l10n.acceptAction,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

Future<void> _handleRespond(
  WidgetRef ref,
  String requestId,
  bool accept,
) async {
  final success = await ref
      .read(srvPointsActionControllerProvider.notifier)
      .respondToDiscount(discountRequestId: requestId, accept: accept);

  if (success) {
    ref.invalidate(providerIncomingTransfersProvider);
    ref.invalidate(providerWalletProvider);
    ref.invalidate(providerTransactionsProvider(null));
  }
}

Color _statusColor(String status) {
  return switch (status) {
    'pending' => AppColors.warning,
    'accepted' => AppColors.tertiary,
    'rejected' => AppColors.error,
    'released' => AppColors.primary,
    _ => AppColors.textMuted,
  };
}

String _statusLabel(String status, dynamic l10n) {
  return switch (status) {
    'pending' => l10n.discountRequestPending,
    'accepted' => l10n.discountRequestAccepted,
    'rejected' => l10n.discountRequestRejected,
    'released' => l10n.discountStatusTransferred,
    'refunded' => l10n.refundedStatus,
    _ => status,
  };
}

String _shortId(String id) {
  return id.length > 8 ? '${id.substring(0, 8)}...' : id;
}
