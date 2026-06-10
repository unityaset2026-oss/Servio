import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/media_entity_type.dart';
import '../domain/media_file.dart';

class MediaRepository {
  const MediaRepository(this._supabase);

  static const _mediaColumns =
      'id, owner_id, entity_type, entity_id, object_key, url, mime_type, '
      'size_bytes, width, height, duration_seconds, created_at';

  final SupabaseClient _supabase;

  Future<Map<String, dynamic>> createSignedUploadUrl({
    required MediaEntityType entityType,
    required String entityId,
    required String fileName,
    required String contentType,
    required int sizeBytes,
  }) async {
    return SupabaseErrorMapper.guard(
      'MediaRepository.createSignedUploadUrl',
      () async {
        final response = await _supabase.functions.invoke(
          'create-r2-upload-url',
          body: {
            'entity_type': entityType.name,
            'entity_id': entityId,
            'file_name': fileName,
            'content_type': contentType,
            'size_bytes': sizeBytes,
          },
        );
        return Map<String, dynamic>.from(response.data as Map);
      },
    );
  }

  Future<MediaFile> saveMetadata(MediaFile mediaFile) async {
    return SupabaseErrorMapper.guard('MediaRepository.saveMetadata', () async {
      final response = await _supabase
          .from('media_files')
          .insert(mediaFile.toJson())
          .select(_mediaColumns)
          .single();
      return MediaFile.fromJson(response);
    });
  }

  Future<void> uploadFile({
    required Uri signedUrl,
    required File file,
    required String contentType,
  }) async {
    throw UnimplementedError('R2 signed URL upload will be implemented later.');
  }

  Future<void> deleteMedia(String objectKey) async {
    return SupabaseErrorMapper.guard('MediaRepository.deleteMedia', () async {
      await _supabase.functions.invoke(
        'delete-r2-object',
        body: {'object_key': objectKey},
      );
    });
  }
}
