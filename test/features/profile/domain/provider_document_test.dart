import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/provider_document.dart';
import 'package:servio/l10n/generated/app_localizations_tr.dart';

void main() {
  final l10n = AppLocalizationsTr();

  group('ProviderDocument', () {
    final fullJson = {
      'id': 'doc-1',
      'provider_id': 'prov-1',
      'file_url': 'https://example.com/doc.pdf',
      'document_type_id': 'dt-1',
      'document_type': 'Vergi Levhasi',
      'title': 'Tax Certificate',
      'status': 'approved',
      'admin_note': 'Looks good',
      'reviewed_by': 'admin-1',
      'reviewed_at': '2026-06-11T12:00:00Z',
      'created_at': '2026-06-10T12:00:00Z',
      'updated_at': '2026-06-11T12:00:00Z',
    };

    test('fromJson parses full provider document', () {
      final doc = ProviderDocument.fromJson(fullJson);

      expect(doc.id, 'doc-1');
      expect(doc.providerId, 'prov-1');
      expect(doc.fileUrl, 'https://example.com/doc.pdf');
      expect(doc.documentTypeId, 'dt-1');
      expect(doc.documentType, 'Vergi Levhasi');
      expect(doc.title, 'Tax Certificate');
      expect(doc.status, ProviderDocumentStatus.approved);
      expect(doc.adminNote, 'Looks good');
      expect(doc.reviewedBy, 'admin-1');
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'doc-2',
        'provider_id': 'prov-2',
        'file_url': 'https://example.com/doc2.pdf',
      };

      final doc = ProviderDocument.fromJson(minimalJson);

      expect(doc.status, ProviderDocumentStatus.pending);
      expect(doc.documentTypeId, isNull);
      expect(doc.documentType, isNull);
      expect(doc.title, isNull);
      expect(doc.adminNote, isNull);
      expect(doc.reviewedBy, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final doc = ProviderDocument.fromJson(fullJson);

      expect(doc.providerId, 'prov-1');
      expect(doc.fileUrl, 'https://example.com/doc.pdf');
      expect(doc.documentTypeId, 'dt-1');
      expect(doc.adminNote, 'Looks good');
      expect(doc.reviewedBy, 'admin-1');
    });

    test('toJson uses status.value', () {
      final doc = ProviderDocument(
        id: 'doc-1',
        providerId: 'prov-1',
        fileUrl: 'https://example.com/doc.pdf',
        status: ProviderDocumentStatus.rejected,
      );

      final json = doc.toJson();

      expect(json['status'], 'rejected');
    });
  });

  group('ProviderDocumentStatus', () {
    test('has three status values', () {
      expect(ProviderDocumentStatus.values.length, 3);
      expect(ProviderDocumentStatus.values, [
        ProviderDocumentStatus.pending,
        ProviderDocumentStatus.approved,
        ProviderDocumentStatus.rejected,
      ]);
    });

    test('label returns Turkish labels', () {
      expect(ProviderDocumentStatus.pending.label(l10n), l10n.underReview);
      expect(ProviderDocumentStatus.approved.label(l10n), l10n.approved);
      expect(ProviderDocumentStatus.rejected.label(l10n), l10n.rejectedLabel);
    });
  });
}
