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
      commissionAmount: (json['commission_amount'] as num).toDouble(),
      providerAmount: (json['provider_amount'] as num).toDouble(),
      iyzicoPaymentId: json['iyzico_payment_id'] as String?,
      iyzicoConversationId: json['iyzico_conversation_id'] as String?,
      status:
          $enumDecodeNullable(_$TransactionStatusEnumMap, json['status']) ??
          TransactionStatus.pending,
      paidAt: json['paid_at'] == null
          ? null
          : DateTime.parse(json['paid_at'] as String),
      transferredAt: json['transferred_at'] == null
          ? null
          : DateTime.parse(json['transferred_at'] as String),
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
      'commission_amount': instance.commissionAmount,
      'provider_amount': instance.providerAmount,
      'iyzico_payment_id': instance.iyzicoPaymentId,
      'iyzico_conversation_id': instance.iyzicoConversationId,
      'status': _$TransactionStatusEnumMap[instance.status]!,
      'paid_at': instance.paidAt?.toIso8601String(),
      'transferred_at': instance.transferredAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

const _$TransactionStatusEnumMap = {
  TransactionStatus.pending: 'pending',
  TransactionStatus.paid: 'paid',
  TransactionStatus.failed: 'failed',
  TransactionStatus.refunded: 'refunded',
  TransactionStatus.transferred: 'transferred',
};
