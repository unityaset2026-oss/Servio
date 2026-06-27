// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ConversationSummaryImpl _$$ConversationSummaryImplFromJson(
  Map<String, dynamic> json,
) => _$ConversationSummaryImpl(
  id: json['id'] as String,
  jobId: json['job_id'] as String?,
  customerId: json['customer_id'] as String,
  providerId: json['provider_id'] as String,
  otherPartyName: json['other_party_name'] as String? ?? 'Bilinmeyen Kullanıcı',
  otherPartyAvatarUrl: json['other_party_avatar_url'] as String?,
  lastMessageText: json['last_message_text'] as String?,
  lastMessageAt: json['last_message_at'] == null
      ? null
      : DateTime.parse(json['last_message_at'] as String),
  unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  jobTitle: json['job_title'] as String?,
  jobStatus: json['job_status'] as String?,
  jobCity: json['job_city'] as String?,
  jobDistrict: json['job_district'] as String?,
  jobLatitude: (json['job_latitude'] as num?)?.toDouble(),
  jobLongitude: (json['job_longitude'] as num?)?.toDouble(),
  acceptedOfferId: json['accepted_offer_id'] as String?,
  latestOfferId: json['latest_offer_id'] as String?,
  latestOfferStatus: json['latest_offer_status'] as String?,
  latestOfferPrice: (json['latest_offer_price'] as num?)?.toDouble(),
  appointmentStartAt: json['appointment_start_at'] == null
      ? null
      : DateTime.parse(json['appointment_start_at'] as String),
  appointmentStatus: json['appointment_status'] as String?,
  paymentStatus: json['payment_status'] as String?,
);

Map<String, dynamic> _$$ConversationSummaryImplToJson(
  _$ConversationSummaryImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'job_id': instance.jobId,
  'customer_id': instance.customerId,
  'provider_id': instance.providerId,
  'other_party_name': instance.otherPartyName,
  'other_party_avatar_url': instance.otherPartyAvatarUrl,
  'last_message_text': instance.lastMessageText,
  'last_message_at': instance.lastMessageAt?.toIso8601String(),
  'unread_count': instance.unreadCount,
  'created_at': instance.createdAt?.toIso8601String(),
  'job_title': instance.jobTitle,
  'job_status': instance.jobStatus,
  'job_city': instance.jobCity,
  'job_district': instance.jobDistrict,
  'job_latitude': instance.jobLatitude,
  'job_longitude': instance.jobLongitude,
  'accepted_offer_id': instance.acceptedOfferId,
  'latest_offer_id': instance.latestOfferId,
  'latest_offer_status': instance.latestOfferStatus,
  'latest_offer_price': instance.latestOfferPrice,
  'appointment_start_at': instance.appointmentStartAt?.toIso8601String(),
  'appointment_status': instance.appointmentStatus,
  'payment_status': instance.paymentStatus,
};
