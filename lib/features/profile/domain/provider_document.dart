import 'package:freezed_annotation/freezed_annotation.dart';

part 'provider_document.freezed.dart';
part 'provider_document.g.dart';

@freezed
class ProviderDocument with _$ProviderDocument {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProviderDocument({
    required String id,
    required String providerId,
    required String fileUrl,
    String? documentTypeId,
    String? documentType,
    String? title,
    @Default(ProviderDocumentStatus.pending) ProviderDocumentStatus status,
    String? adminNote,
    String? reviewedBy,
    DateTime? reviewedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ProviderDocument;

  factory ProviderDocument.fromJson(Map<String, dynamic> json) =>
      _$ProviderDocumentFromJson(json);
}

enum ProviderDocumentStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('approved')
  approved,
  @JsonValue('rejected')
  rejected,
}

extension ProviderDocumentStatusX on ProviderDocumentStatus {
  String get label {
    return switch (this) {
      ProviderDocumentStatus.pending => 'İncelemede',
      ProviderDocumentStatus.approved => 'Onaylı',
      ProviderDocumentStatus.rejected => 'Reddedildi',
    };
  }
}
