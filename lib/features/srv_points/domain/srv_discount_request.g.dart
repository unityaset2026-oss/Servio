// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'srv_discount_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SrvDiscountRequestImpl _$$SrvDiscountRequestImplFromJson(
  Map<String, dynamic> json,
) => _$SrvDiscountRequestImpl(
  id: json['id'] as String,
  jobId: json['job_id'] as String,
  offerId: json['offer_id'] as String,
  customerId: json['customer_id'] as String,
  providerId: json['provider_id'] as String,
  pointsAmount: (json['points_amount'] as num).toInt(),
  discountRate: (json['discount_rate'] as num).toDouble(),
  status: json['status'] as String? ?? 'pending',
  holdTransactionId: json['hold_transaction_id'] as String?,
  customerName: json['customer_name'] as String?,
  jobTitle: json['job_title'] as String?,
  offerPrice: (json['offer_price'] as num?)?.toDouble(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  respondedAt: json['responded_at'] == null
      ? null
      : DateTime.parse(json['responded_at'] as String),
  releasedAt: json['released_at'] == null
      ? null
      : DateTime.parse(json['released_at'] as String),
);

Map<String, dynamic> _$$SrvDiscountRequestImplToJson(
  _$SrvDiscountRequestImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'job_id': instance.jobId,
  'offer_id': instance.offerId,
  'customer_id': instance.customerId,
  'provider_id': instance.providerId,
  'points_amount': instance.pointsAmount,
  'discount_rate': instance.discountRate,
  'status': instance.status,
  'hold_transaction_id': instance.holdTransactionId,
  'created_at': instance.createdAt?.toIso8601String(),
  'responded_at': instance.respondedAt?.toIso8601String(),
  'released_at': instance.releasedAt?.toIso8601String(),
};
