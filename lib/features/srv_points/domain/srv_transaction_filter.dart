import 'srv_transaction_type.dart';
import 'srv_transaction_status.dart';

enum SrvTransactionFilter {
  all,
  earned,
  sent,
  spent,
  pending,
  underReview;

  String get label {
    switch (this) {
      case SrvTransactionFilter.all:
        return 'Tümü';
      case SrvTransactionFilter.earned:
        return 'Kazanılan';
      case SrvTransactionFilter.sent:
        return 'Gönderilen';
      case SrvTransactionFilter.spent:
        return 'Harcama';
      case SrvTransactionFilter.pending:
        return 'Bekleyen';
      case SrvTransactionFilter.underReview:
        return 'İncelemede';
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
