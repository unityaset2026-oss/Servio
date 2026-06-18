import 'package:json_annotation/json_annotation.dart';

enum AppointmentStatus {
  scheduled,
  @JsonValue('provider_en_route')
  providerEnRoute,
  @JsonValue('in_progress')
  inProgress,
  completed,
  cancelled,
}

extension AppointmentStatusX on AppointmentStatus {
  String get value {
    return switch (this) {
      AppointmentStatus.providerEnRoute => 'provider_en_route',
      AppointmentStatus.inProgress => 'in_progress',
      _ => name,
    };
  }

  String get label {
    return switch (this) {
      AppointmentStatus.scheduled => 'Planlandi',
      AppointmentStatus.providerEnRoute => 'Yolda',
      AppointmentStatus.inProgress => 'Devam Ediyor',
      AppointmentStatus.completed => 'Tamamlandi',
      AppointmentStatus.cancelled => 'Iptal Edildi',
    };
  }
}
