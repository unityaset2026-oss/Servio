import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/media/domain/media_file.dart';
import 'package:servio/features/media/domain/media_entity_type.dart';

void main() {
  group('MediaFile', () {
    final fullJson = {
      'id': 'mf-1',
      'owner_id': 'user-1',
      'entity_type': 'portfolio',
      'entity_id': 'prov-1',
      'object_key': 'portfolio/user-1/image.jpg',
      'url': 'https://example.com/image.jpg',
      'mime_type': 'image/jpeg',
      'size_bytes': 1024000,
      'width': 1920,
      'height': 1080,
      'duration_seconds': null,
      'created_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full media file', () {
      final mf = MediaFile.fromJson(fullJson);

      expect(mf.id, 'mf-1');
      expect(mf.ownerId, 'user-1');
      expect(mf.entityType, MediaEntityType.portfolio);
      expect(mf.entityId, 'prov-1');
      expect(mf.objectKey, 'portfolio/user-1/image.jpg');
      expect(mf.url, 'https://example.com/image.jpg');
      expect(mf.mimeType, 'image/jpeg');
      expect(mf.sizeBytes, 1024000);
      expect(mf.width, 1920);
      expect(mf.height, 1080);
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'mf-2',
        'owner_id': 'user-2',
        'entity_type': 'avatar',
        'entity_id': 'user-2',
        'object_key': 'avatars/user-2.jpg',
        'url': 'https://example.com/avatar.jpg',
        'mime_type': 'image/png',
        'size_bytes': 50000,
      };

      final mf = MediaFile.fromJson(minimalJson);

      expect(mf.width, isNull);
      expect(mf.height, isNull);
      expect(mf.durationSeconds, isNull);
      expect(mf.createdAt, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final mf = MediaFile.fromJson(fullJson);

      expect(mf.ownerId, 'user-1');
      expect(mf.entityType, MediaEntityType.portfolio);
      expect(mf.entityId, 'prov-1');
      expect(mf.sizeBytes, 1024000);
      expect(mf.mimeType, 'image/jpeg');
    });

    test('toJson uses entityType.value', () {
      final mf = MediaFile(
        id: 'mf-1',
        ownerId: 'user-1',
        entityType: MediaEntityType.providerDocument,
        entityId: 'doc-1',
        objectKey: 'docs/doc-1.pdf',
        url: 'https://example.com/doc.pdf',
        mimeType: 'application/pdf',
        sizeBytes: 100000,
      );

      final json = mf.toJson();

      expect(json['entity_type'], 'provider_document');
    });
  });
}
