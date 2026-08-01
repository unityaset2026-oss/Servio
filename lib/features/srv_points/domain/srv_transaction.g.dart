// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'srv_transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SrvTransactionImpl _$$SrvTransactionImplFromJson(Map<String, dynamic> json) =>
    _$SrvTransactionImpl(
      id: json['id'] as String,
      jobId: json['job_id'] as String?,
      appointmentId: json['appointment_id'] as String?,
      offerId: json['offer_id'] as String?,
      fromProfileId: json['from_profile_id'] as String?,
      toProfileId: json['to_profile_id'] as String?,
      fromProviderId: json['from_provider_id'] as String?,
      toProviderId: json['to_provider_id'] as String?,
      transactionType: $enumDecode(
        _$SrvTransactionTypeEnumMap,
        json['transaction_type'],
      ),
      pointsAmount: (json['points_amount'] as num).toInt(),
      status:
          $enumDecodeNullable(_$SrvTransactionStatusEnumMap, json['status']) ??
          SrvTransactionStatus.approved,
      riskFlag: json['risk_flag'] as bool? ?? false,
      riskReason: json['risk_reason'] as String?,
      adminNote: json['admin_note'] as String?,
      createdBy: json['created_by'] as String? ?? 'system',
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      confirmedAt: json['confirmed_at'] == null
          ? null
          : DateTime.parse(json['confirmed_at'] as String),
    );

Map<String, dynamic> _$$SrvTransactionImplToJson(
  _$SrvTransactionImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'job_id': instance.jobId,
  'appointment_id': instance.appointmentId,
  'offer_id': instance.offerId,
  'from_profile_id': instance.fromProfileId,
  'to_profile_id': instance.toProfileId,
  'from_provider_id': instance.fromProviderId,
  'to_provider_id': instance.toProviderId,
  'transaction_type': _$SrvTransactionTypeEnumMap[instance.transactionType]!,
  'points_amount': instance.pointsAmount,
  'status': _$SrvTransactionStatusEnumMap[instance.status]!,
  'risk_flag': instance.riskFlag,
  'risk_reason': instance.riskReason,
  'admin_note': instance.adminNote,
  'created_by': instance.createdBy,
  'created_at': instance.createdAt?.toIso8601String(),
  'confirmed_at': instance.confirmedAt?.toIso8601String(),
};

const _$SrvTransactionTypeEnumMap = {
  SrvTransactionType.serviceReward: 'service_reward',
  SrvTransactionType.providerSatisfactionBonus: 'provider_satisfaction_bonus',
  SrvTransactionType.providerDissatisfactionPenalty:
      'provider_dissatisfaction_penalty',
  SrvTransactionType.discountTransferHold: 'discount_transfer_hold',
  SrvTransactionType.discountTransferRelease: 'discount_transfer_release',
  SrvTransactionType.discountTransferRefund: 'discount_transfer_refund',
  SrvTransactionType.adSpend: 'ad_spend',
  SrvTransactionType.campaignBoost: 'campaign_boost',
  SrvTransactionType.refund: 'refund',
  SrvTransactionType.adminAdjustment: 'admin_adjustment',
};

const _$SrvTransactionStatusEnumMap = {
  SrvTransactionStatus.approved: 'approved',
  SrvTransactionStatus.pending: 'pending',
  SrvTransactionStatus.underReview: 'under_review',
  SrvTransactionStatus.cancelled: 'cancelled',
  SrvTransactionStatus.refunded: 'refunded',
};
