import 'package:json_annotation/json_annotation.dart';

enum AppointmentStatus {
  scheduled,
  @JsonValue('in_progress')
  inProgress,
  completed,
  cancelled,
}
