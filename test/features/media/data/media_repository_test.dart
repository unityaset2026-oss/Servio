import 'dart:io';
import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/media/data/media_repository.dart';
import 'package:servio/features/media/domain/media_entity_type.dart';
import 'package:servio/features/media/domain/media_file.dart';
import 'package:servio/core/services/r2_upload_service.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}
class MockFunctionsClient extends Mock implements FunctionsClient {}
class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}
class MockPostgrestFilterBuilder extends Mock implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {}

class FakePostgrestTransformBuilder<T> extends Fake implements PostgrestTransformBuilder<T> {
  final T _value;
  FakePostgrestTransformBuilder(this._value);

  @override
  Future<T2> then<T2>(FutureOr<T2> Function(T) onValue, {Function? onError}) {
    return Future.value(onValue(_value));
  }
}

class MockR2UploadService extends Mock implements R2UploadService {}
class MockFile extends Mock implements File {}
class MockUser extends Mock implements User {}
class MockGoTrueClient extends Mock implements GoTrueClient {}

void main() {
  late MediaRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockFunctionsClient mockFunctions;
  late MockR2UploadService mockR2Service;
  late MockUser mockUser;
  late MockGoTrueClient mockAuth;

  setUpAll(() {
    registerFallbackValue(MediaEntityType.job);
    registerFallbackValue(Uri.parse('https://example.com'));
    registerFallbackValue(File(''));
    registerFallbackValue(const MediaFile(
      id: '',
      ownerId: '',
      entityType: MediaEntityType.job,
      entityId: '',
      objectKey: '',
      url: '',
      mimeType: '',
      sizeBytes: 0,
    ));
  });

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockFunctions = MockFunctionsClient();
    mockR2Service = MockR2UploadService();
    mockUser = MockUser();
    mockAuth = MockGoTrueClient();

    when(() => mockSupabase.functions).thenReturn(mockFunctions);
    when(() => mockSupabase.auth).thenReturn(mockAuth);
    when(() => mockAuth.currentUser).thenReturn(mockUser);
    when(() => mockUser.id).thenReturn('user-1');

    repository = MediaRepository(mockSupabase, mockR2Service);
  });

  group('MediaRepository', () {
    test('createSignedUploadUrl calls edge function', () async {
      final response = FunctionResponse(
        data: {
          'upload_url': 'https://upload.url',
          'object_key': 'key-1',
          'public_url': 'https://public.url',
        },
        status: 200,
      );

      when(() => mockFunctions.invoke(
        'create-r2-upload-url',
        body: any(named: 'body'),
      )).thenAnswer((_) async => response);

      final result = await repository.createSignedUploadUrl(
        entityType: MediaEntityType.job,
        entityId: 'job-1',
        fileName: 'test.jpg',
        contentType: 'image/jpeg',
        sizeBytes: 1024,
      );

      expect(result['upload_url'], 'https://upload.url');
      verify(() => mockFunctions.invoke(
        'create-r2-upload-url',
        body: {
          'entity_type': 'job',
          'entity_id': 'job-1',
          'file_name': 'test.jpg',
          'content_type': 'image/jpeg',
          'size_bytes': 1024,
        },
      )).called(1);
    });

    test('uploadMedia performs full sequence', () async {
      final mockFile = MockFile();
      when(() => mockFile.length()).thenAnswer((_) async => 1024);

      // 1. Mock createSignedUploadUrl
      when(() => mockFunctions.invoke(any(), body: any(named: 'body')))
          .thenAnswer((_) async => FunctionResponse(
                data: {
                  'upload_url': 'https://upload.url',
                  'object_key': 'key-1',
                  'public_url': 'https://public.url',
                },
                status: 200,
              ));

      // 2. Mock R2 upload
      when(() => mockR2Service.uploadWithSignedUrl(
            signedUrl: any(named: 'signedUrl'),
            file: any(named: 'file'),
            contentType: any(named: 'contentType'),
          )).thenAnswer((_) async => {});

      // 3. Mock saveMetadata
      final mockQueryBuilder = MockSupabaseQueryBuilder();
      final mockFilterBuilder = MockPostgrestFilterBuilder();
      final fakeTransformBuilder = FakePostgrestTransformBuilder<Map<String, dynamic>>({
        'id': 'uuid-1',
        'owner_id': 'user-1',
        'entity_type': 'job',
        'entity_id': 'job-1',
        'object_key': 'key-1',
        'url': 'https://public.url',
        'mime_type': 'image/jpeg',
        'size_bytes': 1024,
      });

      when(() => mockSupabase.from('media_files')).thenAnswer((_) => mockQueryBuilder);
      when(() => mockQueryBuilder.insert(any())).thenAnswer((_) => mockFilterBuilder);
      when(() => mockFilterBuilder.select(any())).thenAnswer((_) => mockFilterBuilder);
      when(() => mockFilterBuilder.single()).thenAnswer((_) => fakeTransformBuilder);

      final result = await repository.uploadMedia(
        entityType: MediaEntityType.job,
        entityId: 'job-1',
        file: mockFile,
        fileName: 'test.jpg',
        contentType: 'image/jpeg',
      );

      expect(result.id, 'uuid-1');
      expect(result.url, 'https://public.url');
      
      verify(() => mockR2Service.uploadWithSignedUrl(
        signedUrl: Uri.parse('https://upload.url'),
        file: mockFile,
        contentType: 'image/jpeg',
      )).called(1);
    });
  });
}
