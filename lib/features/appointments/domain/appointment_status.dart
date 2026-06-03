import 'package:json_annotation/json_annotation.dart';

enum AppointmentStatus {
  scheduled,
  confirmed,
  @JsonValue('in_progress')
  inProgress,
  completed,
  cancelled,
  @JsonValue('no_show')
  noShow,
}
