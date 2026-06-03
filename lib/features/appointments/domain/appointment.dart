import 'package:freezed_annotation/freezed_annotation.dart';

import 'appointment_status.dart';

part 'appointment.freezed.dart';
part 'appointment.g.dart';

@freezed
class Appointment with _$Appointment {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Appointment({
    required String id,
    required String jobId,
    required String offerId,
    required String customerId,
    required String providerId,
    required DateTime scheduledAt,
    @Default(AppointmentStatus.scheduled) AppointmentStatus status,
    String? address,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Appointment;

  factory Appointment.fromJson(Map<String, dynamic> json) =>
      _$AppointmentFromJson(json);
}
