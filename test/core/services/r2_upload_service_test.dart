import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/core/services/r2_upload_service.dart';

class MockHttpClient extends Mock implements http.Client {}
class MockFile extends Mock implements File {}

void main() {
  late R2UploadService service;
  late MockHttpClient mockClient;
  late MockFile mockFile;

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.com'));
  });

  setUp(() {
    mockClient = MockHttpClient();
    mockFile = MockFile();
    service = R2UploadService(client: mockClient);
  });

  group('R2UploadService', () {
    final testUri = Uri.parse('https://r2.example.com/upload');
    const testContentType = 'image/jpeg';
    final testBytes = Uint8List.fromList([1, 2, 3, 4]);

    test('uploadWithSignedUrl returns successfully on 200 OK', () async {
      when(() => mockFile.readAsBytes()).thenAnswer((_) async => testBytes);
      when(() => mockClient.put(
        any(),
        body: any(named: 'body'),
        headers: any(named: 'headers'),
      )).thenAnswer((_) async => http.Response('', 200));

      await expectLater(
        service.uploadWithSignedUrl(
          signedUrl: testUri,
          file: mockFile,
          contentType: testContentType,
        ),
        completes,
      );

      verify(() => mockClient.put(
        testUri,
        body: testBytes,
        headers: {
          'Content-Type': testContentType,
          'Content-Length': testBytes.length.toString(),
        },
      )).called(1);
    });

    test('uploadWithSignedUrl returns successfully on 201 Created', () async {
      when(() => mockFile.readAsBytes()).thenAnswer((_) async => testBytes);
      when(() => mockClient.put(
        any(),
        body: any(named: 'body'),
        headers: any(named: 'headers'),
      )).thenAnswer((_) async => http.Response('', 201));

      await expectLater(
        service.uploadWithSignedUrl(
          signedUrl: testUri,
          file: mockFile,
          contentType: testContentType,
        ),
        completes,
      );
    });

    test('uploadWithSignedUrl returns successfully on 204 No Content', () async {
      when(() => mockFile.readAsBytes()).thenAnswer((_) async => testBytes);
      when(() => mockClient.put(
        any(),
        body: any(named: 'body'),
        headers: any(named: 'headers'),
      )).thenAnswer((_) async => http.Response('', 204));

      await expectLater(
        service.uploadWithSignedUrl(
          signedUrl: testUri,
          file: mockFile,
          contentType: testContentType,
        ),
        completes,
      );
    });

    test('uploadWithSignedUrl throws RepositoryException on 403 Forbidden', () async {
      when(() => mockFile.readAsBytes()).thenAnswer((_) async => testBytes);
      when(() => mockClient.put(
        any(),
        body: any(named: 'body'),
        headers: any(named: 'headers'),
      )).thenAnswer((_) async => http.Response('Forbidden', 403));

      expect(
        () => service.uploadWithSignedUrl(
          signedUrl: testUri,
          file: mockFile,
          contentType: testContentType,
        ),
        throwsA(isA<RepositoryException>().having(
          (e) => e.message,
          'message',
          contains('403'),
        )),
      );
    });

    test('uploadWithSignedUrl throws RepositoryException on 500 Server Error', () async {
      when(() => mockFile.readAsBytes()).thenAnswer((_) async => testBytes);
      when(() => mockClient.put(
        any(),
        body: any(named: 'body'),
        headers: any(named: 'headers'),
      )).thenAnswer((_) async => http.Response('Internal Server Error', 500));

      expect(
        () => service.uploadWithSignedUrl(
          signedUrl: testUri,
          file: mockFile,
          contentType: testContentType,
        ),
        throwsA(isA<RepositoryException>().having(
          (e) => e.code,
          'code',
          'upload-failure',
        )),
      );
    });

    test('uploadWithSignedUrl throws RepositoryException on network error', () async {
      when(() => mockFile.readAsBytes()).thenAnswer((_) async => testBytes);
      when(() => mockClient.put(
        any(),
        body: any(named: 'body'),
        headers: any(named: 'headers'),
      )).thenThrow(const SocketException('No internet'));

      expect(
        () => service.uploadWithSignedUrl(
          signedUrl: testUri,
          file: mockFile,
          contentType: testContentType,
        ),
        throwsA(isA<RepositoryException>().having(
          (e) => e.type,
          'type',
          RepositoryFailureType.network,
        )),
      );
    });
  });
}
