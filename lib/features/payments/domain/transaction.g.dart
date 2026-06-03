// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TransactionImpl _$$TransactionImplFromJson(Map<String, dynamic> json) =>
    _$TransactionImpl(
      id: json['id'] as String,
      jobId: json['job_id'] as String,
      offerId: json['offer_id'] as String,
      customerId: json['customer_id'] as String,
      providerId: json['provider_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 15,
      commissionAmount: (json['commission_amount'] as num).toDouble(),
      providerAmount: (json['provider_amount'] as num).toDouble(),
      paymentId: json['payment_id'] as String?,
      paymentTransactionId: json['payment_transaction_id'] as String?,
      subMerchantKey: json['sub_merchant_key'] as String?,
      subMerchantPrice: (json['sub_merchant_price'] as num?)?.toDouble(),
      subMerchantPayoutRate:
          (json['sub_merchant_payout_rate'] as num?)?.toDouble() ?? 85,
      subMerchantPayoutAmount: (json['sub_merchant_payout_amount'] as num?)
          ?.toDouble(),
      paymentStatus:
          $enumDecodeNullable(
            _$TransactionStatusEnumMap,
            json['payment_status'],
          ) ??
          TransactionStatus.pending,
      paidAt: json['paid_at'] == null
          ? null
          : DateTime.parse(json['paid_at'] as String),
      transferredAt: json['transferred_at'] == null
          ? null
          : DateTime.parse(json['transferred_at'] as String),
      refundedAt: json['refunded_at'] == null
          ? null
          : DateTime.parse(json['refunded_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$TransactionImplToJson(_$TransactionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'job_id': instance.jobId,
      'offer_id': instance.offerId,
      'customer_id': instance.customerId,
      'provider_id': instance.providerId,
      'amount': instance.amount,
      'commission_rate': instance.commissionRate,
      'commission_amount': instance.commissionAmount,
      'provider_amount': instance.providerAmount,
      'payment_id': instance.paymentId,
      'payment_transaction_id': instance.paymentTransactionId,
      'sub_merchant_key': instance.subMerchantKey,
      'sub_merchant_price': instance.subMerchantPrice,
      'sub_merchant_payout_rate': instance.subMerchantPayoutRate,
      'sub_merchant_payout_amount': instance.subMerchantPayoutAmount,
      'payment_status': _$TransactionStatusEnumMap[instance.paymentStatus]!,
      'paid_at': instance.paidAt?.toIso8601String(),
      'transferred_at': instance.transferredAt?.toIso8601String(),
      'refunded_at': instance.refundedAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

const _$TransactionStatusEnumMap = {
  TransactionStatus.pending: 'pending',
  TransactionStatus.paid: 'paid',
  TransactionStatus.transferred: 'transferred',
  TransactionStatus.refunded: 'refunded',
  TransactionStatus.partiallyRefunded: 'partially_refunded',
  TransactionStatus.failed: 'failed',
};
