import 'package:json_annotation/json_annotation.dart';

enum NotificationType {
  message,
  offer,
  @JsonValue('offer_accepted')
  offerAccepted,
  appointment,
  payment,
  system,
}
