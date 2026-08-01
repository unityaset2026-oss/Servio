import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../jobs/presentation/controllers/post_acceptance_controller.dart';
import '../../../jobs/presentation/widgets/job_detail_info_row.dart';
import '../../../jobs/presentation/widgets/job_detail_section.dart';
import '../../../payments/domain/transaction_status.dart';
import 'offer_detail_helpers.dart';

class OfferDetailPaymentSection extends StatelessWidget {
  const OfferDetailPaymentSection({super.key, required this.state});

  final PostAcceptanceState state;

  @override
  Widget build(BuildContext context) {
    if (state.transaction == null) {
      return JobDetailSection(
        icon: Icons.payments_outlined,
        title: context.l10n.paymentInfo,
        children: [
          Text(
            context.l10n.noPaymentYet,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textMuted,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    final transaction = state.transaction!;
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '\u20BA');

    return JobDetailSection(
      icon: Icons.payments_rounded,
      title: context.l10n.paymentInfo,
      children: [
        JobDetailInfoRow(
          context.l10n.paidAmount,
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
          context.l10n.paymentStatus,
          Text(
            formatTransactionStatus(transaction.paymentStatus, context.l10n),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: transaction.paymentStatus == TransactionStatus.paid ||
                      transaction.paymentStatus == TransactionStatus.transferred
                  ? AppColors.success
                  : AppColors.warning,
            ),
          ),
        ),
      ],
    );
  }
}
