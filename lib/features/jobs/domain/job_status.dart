import 'package:json_annotation/json_annotation.dart';

enum JobStatus {
  pending,
  offered,
  accepted,
  @JsonValue('in_progress')
  inProgress,
  completed,
  cancelled,
}

extension JobStatusX on JobStatus {
  String get value {
    return switch (this) {
      JobStatus.inProgress => 'in_progress',
      _ => name,
    };
  }
}
