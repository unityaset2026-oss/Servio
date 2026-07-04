import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/srv_transaction.dart';
import '../../domain/srv_transaction_type.dart';
import '../../domain/srv_transaction_status.dart';
import 'srv_status_chip.dart';

class SrvTransactionTile extends StatelessWidget {
  const SrvTransactionTile({super.key, required this.transaction});

  final SrvTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final isEarning = _isEarning(transaction.transactionType);
    final isPending =
        transaction.status == SrvTransactionStatus.pending ||
        transaction.status == SrvTransactionStatus.underReview;

    final prefix = isEarning ? '+' : '-';
    final amountColor = isPending
        ? AppColors.textMuted
        : isEarning
        ? AppColors.tertiary
        : AppColors.error;

    final dateStr = transaction.createdAt != null
        ? _formatDate(transaction.createdAt!)
        : '';

    return ListTile(
      leading: SrvTransactionTypeIcon(type: transaction.transactionType),
      title: Text(
        transaction.transactionType.label(context.l10n),
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dateStr.isNotEmpty)
            Text(
              dateStr,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$prefix${transaction.pointsAmount} SRV',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: amountColor,
            ),
          ),
          const SizedBox(height: 2),
          SrvTransactionStatusChip(status: transaction.status),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
    );
  }

  bool _isEarning(SrvTransactionType type) {
    return switch (type) {
      SrvTransactionType.serviceReward ||
      SrvTransactionType.providerSatisfactionBonus ||
      SrvTransactionType.discountTransferRelease ||
      SrvTransactionType.discountTransferRefund ||
      SrvTransactionType.adminAdjustment => true,
      _ => false,
    };
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}
