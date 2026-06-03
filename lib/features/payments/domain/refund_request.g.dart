// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refund_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RefundRequestImpl _$$RefundRequestImplFromJson(Map<String, dynamic> json) =>
    _$RefundRequestImpl(
      id: json['id'] as String,
      transactionId: json['transaction_id'] as String,
      jobId: json['job_id'] as String,
      requestedBy: json['requested_by'] as String,
      reason: json['reason'] as String,
      amount: (json['amount'] as num).toDouble(),
      status:
          $enumDecodeNullable(_$RefundStatusEnumMap, json['status']) ??
          RefundStatus.pending,
      adminNote: json['admin_note'] as String?,
      iyzicoRefundId: json['iyzico_refund_id'] as String?,
      processedAt: json['processed_at'] == null
          ? null
          : DateTime.parse(json['processed_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$RefundRequestImplToJson(_$RefundRequestImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'transaction_id': instance.transactionId,
      'job_id': instance.jobId,
      'requested_by': instance.requestedBy,
      'reason': instance.reason,
      'amount': instance.amount,
      'status': _$RefundStatusEnumMap[instance.status]!,
      'admin_note': instance.adminNote,
      'iyzico_refund_id': instance.iyzicoRefundId,
      'processed_at': instance.processedAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
    };

const _$RefundStatusEnumMap = {
  RefundStatus.pending: 'pending',
  RefundStatus.approved: 'approved',
  RefundStatus.rejected: 'rejected',
  RefundStatus.processed: 'processed',
};
