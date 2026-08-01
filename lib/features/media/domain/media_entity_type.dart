import 'package:freezed_annotation/freezed_annotation.dart';

enum MediaEntityType {
  avatar,
  job,
  portfolio,
  chat,
  review,
  @JsonValue('provider_document')
  providerDocument,
  campaign,
}
