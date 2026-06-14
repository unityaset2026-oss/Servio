import 'dart:io';
import 'package:http/http.dart' as http;

import '../errors/repository_exception.dart';

class R2UploadService {
  final http.Client? _client;
  const R2UploadService({http.Client? client}) : _client = client;

  Future<void> uploadWithSignedUrl({
    required Uri signedUrl,
    required File file,
    required String contentType,
  }) async {
    try {
      final bytes = await file.readAsBytes();
      final client = _client ?? http.Client();
      
      final response = await client.put(
        signedUrl,
        body: bytes,
        headers: {
          'Content-Type': contentType,
          'Content-Length': bytes.length.toString(),
        },
      );

      // Only close the client if we created it locally
      if (_client == null) {
        client.close();
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return;
      }

      throw RepositoryException(
        RepositoryFailureType.unknown,
        'R2 upload failed with status ${response.statusCode}: ${response.body}',
        code: 'upload-failure',
      );
    } catch (e) {
      if (e is RepositoryException) rethrow;
      throw RepositoryException(
        RepositoryFailureType.network,
        'R2 upload failed: $e',
        code: 'network-error',
      );
    }
  }
}
