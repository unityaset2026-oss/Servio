// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payout_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PayoutRequestImpl _$$PayoutRequestImplFromJson(Map<String, dynamic> json) =>
    _$PayoutRequestImpl(
      id: json['id'] as String,
      providerId: json['provider_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      status:
          $enumDecodeNullable(_$PayoutStatusEnumMap, json['status']) ??
          PayoutStatus.pending,
      adminNote: json['admin_note'] as String?,
      requestedAt: json['requested_at'] == null
          ? null
          : DateTime.parse(json['requested_at'] as String),
      processedAt: json['processed_at'] == null
          ? null
          : DateTime.parse(json['processed_at'] as String),
    );

Map<String, dynamic> _$$PayoutRequestImplToJson(_$PayoutRequestImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'provider_id': instance.providerId,
      'amount': instance.amount,
      'status': _$PayoutStatusEnumMap[instance.status]!,
      'admin_note': instance.adminNote,
      'requested_at': instance.requestedAt?.toIso8601String(),
      'processed_at': instance.processedAt?.toIso8601String(),
    };

const _$PayoutStatusEnumMap = {
  PayoutStatus.pending: 'pending',
  PayoutStatus.approved: 'approved',
  PayoutStatus.paid: 'paid',
  PayoutStatus.rejected: 'rejected',
};
