import 'dart:io';

class R2UploadService {
  const R2UploadService();

  Future<Uri> uploadWithSignedUrl({
    required Uri signedUrl,
    required File file,
    required String contentType,
  }) async {
    throw UnimplementedError('R2 upload will be implemented with signed URLs.');
  }
}
