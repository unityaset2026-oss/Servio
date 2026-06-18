import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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
      return const JobDetailSection(
        icon: Icons.payments_outlined,
        title: 'Ödeme Bilgisi',
        children: [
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
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '\u20BA');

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
            formatTransactionStatus(transaction.paymentStatus),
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
