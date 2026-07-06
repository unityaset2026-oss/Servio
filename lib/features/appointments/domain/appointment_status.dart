import 'package:json_annotation/json_annotation.dart';

import '../../../../l10n/generated/app_localizations.dart';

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

  String label(AppLocalizations l10n) {
    return switch (this) {
      AppointmentStatus.scheduled => l10n.plannedStatus,
      AppointmentStatus.providerEnRoute => l10n.enRouteStatus,
      AppointmentStatus.inProgress => l10n.inProgressStatus,
      AppointmentStatus.completed => l10n.completedStatus,
      AppointmentStatus.cancelled => l10n.cancelledStatus,
    };
  }
}
