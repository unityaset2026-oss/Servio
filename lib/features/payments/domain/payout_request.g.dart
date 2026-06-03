// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payout_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PayoutRequestImpl _$$PayoutRequestImplFromJson(Map<String, dynamic> json) =>
    _$PayoutRequestImpl(
      id: json['id'] as String,
      providerId: json['provider_id'] as String,
      transactionId: json['transaction_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      iban: json['iban'] as String,
      status:
          $enumDecodeNullable(_$PayoutStatusEnumMap, json['status']) ??
          PayoutStatus.pending,
      iyzicoPayoutId: json['iyzico_payout_id'] as String?,
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$PayoutRequestImplToJson(_$PayoutRequestImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'provider_id': instance.providerId,
      'transaction_id': instance.transactionId,
      'amount': instance.amount,
      'iban': instance.iban,
      'status': _$PayoutStatusEnumMap[instance.status]!,
      'iyzico_payout_id': instance.iyzicoPayoutId,
      'completed_at': instance.completedAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
    };

const _$PayoutStatusEnumMap = {
  PayoutStatus.pending: 'pending',
  PayoutStatus.processing: 'processing',
  PayoutStatus.completed: 'completed',
  PayoutStatus.failed: 'failed',
};
