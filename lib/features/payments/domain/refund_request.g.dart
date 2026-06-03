// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refund_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RefundRequestImpl _$$RefundRequestImplFromJson(Map<String, dynamic> json) =>
    _$RefundRequestImpl(
      id: json['id'] as String,
      transactionId: json['transaction_id'] as String,
      requestedBy: json['requested_by'] as String,
      reason: json['reason'] as String,
      status:
          $enumDecodeNullable(_$RefundStatusEnumMap, json['status']) ??
          RefundStatus.requested,
      adminNote: json['admin_note'] as String?,
      requestedAt: json['requested_at'] == null
          ? null
          : DateTime.parse(json['requested_at'] as String),
      processedAt: json['processed_at'] == null
          ? null
          : DateTime.parse(json['processed_at'] as String),
    );

Map<String, dynamic> _$$RefundRequestImplToJson(_$RefundRequestImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'transaction_id': instance.transactionId,
      'requested_by': instance.requestedBy,
      'reason': instance.reason,
      'status': _$RefundStatusEnumMap[instance.status]!,
      'admin_note': instance.adminNote,
      'requested_at': instance.requestedAt?.toIso8601String(),
      'processed_at': instance.processedAt?.toIso8601String(),
    };

const _$RefundStatusEnumMap = {
  RefundStatus.requested: 'requested',
  RefundStatus.approved: 'approved',
  RefundStatus.rejected: 'rejected',
  RefundStatus.refunded: 'refunded',
};
