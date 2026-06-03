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
