import 'package:freezed_annotation/freezed_annotation.dart';

part 'conversation_summary.freezed.dart';
part 'conversation_summary.g.dart';

@freezed
class ConversationSummary with _$ConversationSummary {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ConversationSummary({
    required String id,
    String? jobId,
    required String customerId,
    required String providerId,
    @JsonKey(name: 'other_party_name') @Default('Bilinmeyen Kullanıcı') String otherPartyName,
    String? otherPartyAvatarUrl,
    String? lastMessageText,
    DateTime? lastMessageAt,
    @Default(0) int unreadCount,
    DateTime? createdAt,
    String? jobTitle,
    String? jobStatus,
    String? jobCity,
    String? jobDistrict,
    double? jobLatitude,
    double? jobLongitude,
    String? acceptedOfferId,
    String? latestOfferId,
    String? latestOfferStatus,
    double? latestOfferPrice,
    DateTime? appointmentStartAt,
    String? appointmentStatus,
    String? paymentStatus,
  }) = _ConversationSummary;

  factory ConversationSummary.fromJson(Map<String, dynamic> json) =>
      _$ConversationSummaryFromJson(json);
}
