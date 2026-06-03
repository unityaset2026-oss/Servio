import 'package:json_annotation/json_annotation.dart';

enum AppointmentStatus {
  scheduled,
  @JsonValue('in_progress')
  inProgress,
  completed,
  cancelled,
}

extension AppointmentStatusX on AppointmentStatus {
  String get value {
    return switch (this) {
      AppointmentStatus.inProgress => 'in_progress',
      _ => name,
    };
  }
}
