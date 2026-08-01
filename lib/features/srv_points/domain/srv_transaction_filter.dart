import '../../../../l10n/generated/app_localizations.dart';
import 'srv_transaction_type.dart';
import 'srv_transaction_status.dart';

enum SrvTransactionFilter {
  all,
  earned,
  sent,
  spent,
  pending,
  underReview;

  String label(AppLocalizations l10n) {
    switch (this) {
      case SrvTransactionFilter.all:
        return l10n.allLabel;
      case SrvTransactionFilter.earned:
        return l10n.earnedLabel;
      case SrvTransactionFilter.sent:
        return l10n.sentLabel;
      case SrvTransactionFilter.spent:
        return l10n.spendLabel;
      case SrvTransactionFilter.pending:
        return l10n.walletSummaryPending;
      case SrvTransactionFilter.underReview:
        return l10n.underReview;
    }
  }

  List<String>? customerTypeList() {
    switch (this) {
      case SrvTransactionFilter.all:
        return null;
      case SrvTransactionFilter.earned:
        return [
          SrvTransactionType.serviceReward.value,
          SrvTransactionType.discountTransferRefund.value,
          SrvTransactionType.adminAdjustment.value,
        ];
      case SrvTransactionFilter.sent:
        return [
          SrvTransactionType.discountTransferHold.value,
          SrvTransactionType.discountTransferRelease.value,
        ];
      case SrvTransactionFilter.spent:
        return null;
      case SrvTransactionFilter.pending:
        return null;
      case SrvTransactionFilter.underReview:
        return null;
    }
  }

  List<String>? providerTypeList() {
    switch (this) {
      case SrvTransactionFilter.all:
        return null;
      case SrvTransactionFilter.earned:
        return [
          SrvTransactionType.providerSatisfactionBonus.value,
          SrvTransactionType.discountTransferRelease.value,
          SrvTransactionType.adminAdjustment.value,
        ];
      case SrvTransactionFilter.sent:
        return null;
      case SrvTransactionFilter.spent:
        return [
          SrvTransactionType.adSpend.value,
          SrvTransactionType.campaignBoost.value,
          SrvTransactionType.providerDissatisfactionPenalty.value,
        ];
      case SrvTransactionFilter.pending:
        return null;
      case SrvTransactionFilter.underReview:
        return null;
    }
  }

  String? statusFilter() {
    switch (this) {
      case SrvTransactionFilter.pending:
        return SrvTransactionStatus.pending.value;
      case SrvTransactionFilter.underReview:
        return SrvTransactionStatus.underReview.value;
      default:
        return null;
    }
  }
}
