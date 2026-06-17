import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../errors/repository_exception.dart';

class R2UploadService {
  final http.Client? _client;
  const R2UploadService({http.Client? client}) : _client = client;

  static const _maxRetries = 3;
  static const _baseDelayMs = 1000;

  Future<void> uploadWithSignedUrl({
    required Uri signedUrl,
    required File file,
    required String contentType,
  }) async {
    final bytes = await file.readAsBytes();

    // Enforce a 10 MB hard limit before upload
    const maxBytes = 10 * 1024 * 1024;
    if (bytes.length > maxBytes) {
      throw RepositoryException(
        RepositoryFailureType.unknown,
        'Dosya boyutu 10 MB\'dan büyük olamaz (${(bytes.length / (1024 * 1024)).toStringAsFixed(1)} MB)',
        code: 'file-too-large',
      );
    }

    final client = _client ?? http.Client();
    try {
      int attempt = 0;

      while (true) {
        attempt++;
        try {
          final response = await client.put(
            signedUrl,
            body: bytes,
            headers: {
              'Content-Type': contentType,
              'Content-Length': bytes.length.toString(),
            },
          );

          if (response.statusCode >= 200 && response.statusCode < 300) {
            return;
          }

          // 5xx errors are transient — retry
          if (response.statusCode >= 500 && attempt < _maxRetries) {
            await Future.delayed(
              Duration(milliseconds: _baseDelayMs * attempt),
            );
            continue;
          }

          throw RepositoryException(
            RepositoryFailureType.unknown,
            'R2 upload failed with status ${response.statusCode}: ${response.body}',
            code: 'upload-failure',
          );
        } on http.ClientException {
          if (attempt < _maxRetries) {
            await Future.delayed(
              Duration(milliseconds: _baseDelayMs * attempt),
            );
            continue;
          }
          rethrow;
        }
      }
    } catch (e) {
      if (e is RepositoryException) rethrow;
      throw RepositoryException(
        RepositoryFailureType.network,
        'R2 upload failed after $_maxRetries attempts: $e',
        code: 'network-error',
      );
    } finally {
      if (_client == null) {
        client.close();
      }
    }
  }
}
