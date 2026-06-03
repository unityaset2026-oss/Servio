import 'package:json_annotation/json_annotation.dart';

enum TransactionStatus {
  pending,
  paid,
  transferred,
  refunded,
  @JsonValue('partially_refunded')
  partiallyRefunded,
  failed,
}
