import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servio/features/jobs/data/job_repository.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/jobs/presentation/controllers/job_detail_controller.dart';
import 'package:servio/features/media/data/media_repository.dart';
import 'package:servio/features/offers/data/offer_repository.dart';
import 'package:servio/features/jobs/presentation/models/editable_job_image.dart';
import 'package:servio/features/media/domain/media_file.dart';
import 'package:servio/features/media/domain/media_entity_type.dart';
import 'dart:io';

class MockJobRepository extends Mock implements JobRepository {}
class MockOfferRepository extends Mock implements OfferRepository {}
class MockMediaRepository extends Mock implements MediaRepository {}
class MockRef extends Mock implements Ref {}

void main() {
  late JobDetailController controller;
  late MockJobRepository mockJobRepo;
  late MockOfferRepository mockOfferRepo;
  late MockMediaRepository mockMediaRepo;
  late MockRef mockRef;
  late Job initialJob;

  setUpAll(() {
    registerFallbackValue(MediaEntityType.job);
    registerFallbackValue(File(''));
  });

  setUp(() {
    mockJobRepo = MockJobRepository();
    mockOfferRepo = MockOfferRepository();
    mockMediaRepo = MockMediaRepository();
    mockRef = MockRef();
    initialJob = Job(
      id: 'job-1',
      customerId: 'user-1',
      categoryId: 'cat-1',
      title: 'Initial Title',
      imageUrls: ['url-1', 'url-2'],
    );

    controller = JobDetailController(
      jobRepository: mockJobRepo,
      offerRepository: mockOfferRepo,
      mediaRepository: mockMediaRepo,
      ref: mockRef,
      initialJob: initialJob,
      publicBaseUrl: 'https://r2.example.com',
    );
  });

  group('JobDetailController Media Editing', () {
    test('loadJobMedia extracts objectKey from URL when metadata is missing (orphan cleanup)', () async {
      when(() => mockMediaRepo.getMediaForEntity(MediaEntityType.job, 'job-1'))
          .thenAnswer((_) async => []); // No metadata

      await controller.loadJobMedia();

      expect(controller.state.images.length, 2);
      // url-1 -> https://r2.example.com/url-1
      // initialJob has 'url-1', 'url-2'. If they don't start with baseUrl, objectKey is null.
      // Let's update initialJob in this test to have valid URLs.
      
      final jobWithR2Urls = initialJob.copyWith(
        imageUrls: ['https://r2.example.com/path/key1.jpg', 'https://other.com/key2.jpg'],
      );
      
      final controller2 = JobDetailController(
        jobRepository: mockJobRepo,
        offerRepository: mockOfferRepo,
        mediaRepository: mockMediaRepo,
        ref: mockRef,
        initialJob: jobWithR2Urls,
        publicBaseUrl: 'https://r2.example.com',
      );

      await controller2.loadJobMedia();
      expect(controller2.state.images[0].objectKey, 'path/key1.jpg');
      expect(controller2.state.images[1].objectKey, isNull); // Different domain
    });

    test('loadJobMedia loads metadata and maps to EditableJobImage', () async {
      final mediaFiles = [
        MediaFile(
          id: 'media-1',
          ownerId: 'user-1',
          entityType: MediaEntityType.job,
          entityId: 'job-1',
          objectKey: 'key-1',
          url: 'url-1',
          mimeType: 'image/jpeg',
          sizeBytes: 100,
        ),
      ];

      when(() => mockMediaRepo.getMediaForEntity(MediaEntityType.job, 'job-1'))
          .thenAnswer((_) async => mediaFiles);

      await controller.loadJobMedia();

      expect(controller.state.images.length, 2);
      expect(controller.state.images[0].url, 'url-1');
      expect(controller.state.images[0].objectKey, 'key-1');
      expect(controller.state.images[0].sourceType, EditableJobImageSource.remote);
      expect(controller.state.images[1].url, 'url-2');
      expect(controller.state.images[1].objectKey, isNull);
    });

    test('addLocalImages adds images to state', () {
      controller.addLocalImages(['path/to/img.png']);
      expect(controller.state.images.length, 1);
      expect(controller.state.images[0].sourceType, EditableJobImageSource.local);
      expect(controller.state.images[0].localPath, 'path/to/img.png');
    });

    test('markImageForRemoval toggles deletion flag', () async {
      when(() => mockMediaRepo.getMediaForEntity(any(), any())).thenAnswer((_) async => []);
      await controller.loadJobMedia(); // sets 2 images from initialJob
      
      final firstId = controller.state.images[0].id;
      controller.markImageForRemoval(firstId);
      expect(controller.state.images[0].isMarkedForDeletion, isTrue);
      
      controller.markImageForRemoval(firstId);
      expect(controller.state.images[0].isMarkedForDeletion, isFalse);
    });

    test('saveChanges uploads new images and updates job', () async {
      // Mock load media
      when(() => mockMediaRepo.getMediaForEntity(any(), any())).thenAnswer((_) async => []);
      await controller.loadJobMedia(); // images: [url-1, url-2]

      // Mark url-1 for deletion
      controller.markImageForRemoval(controller.state.images[0].id);

      // Add local image
      controller.addLocalImages(['path/new.png']);

      // Mock upload
      final newMedia = MediaFile(
        id: 'media-new',
        ownerId: 'u1',
        entityType: MediaEntityType.job,
        entityId: 'job-1',
        objectKey: 'key-new',
        url: 'url-new',
        mimeType: 'image/png',
        sizeBytes: 200,
      );
      when(() => mockMediaRepo.uploadMedia(
        entityType: any(named: 'entityType'),
        entityId: any(named: 'entityId'),
        file: any(named: 'file'),
        fileName: any(named: 'fileName'),
        contentType: any(named: 'contentType'),
      )).thenAnswer((_) async => newMedia);

      // Mock update job
      when(() => mockJobRepo.updateJob(any(), any())).thenAnswer((_) async => initialJob.copyWith(
        imageUrls: ['url-2', 'url-new'],
      ));

      // Mock cleanup
      when(() => mockMediaRepo.deleteMedia(any())).thenAnswer((_) async => {});
      when(() => mockMediaRepo.deleteMediaFileRecord(any())).thenAnswer((_) async => {});

      final success = await controller.saveChanges(title: 'New Title');

      expect(success, isTrue);
      expect(controller.state.job.imageUrls, ['url-2', 'url-new']);
      verify(() => mockMediaRepo.uploadMedia(
        entityType: MediaEntityType.job,
        entityId: 'job-1',
        file: any(named: 'file'),
        fileName: 'new.png',
        contentType: 'image/png',
      )).called(1);
      
      verify(() => mockJobRepo.updateJob('job-1', any(that: containsPair('image_urls', ['url-2', 'url-new'])))).called(1);
    });

    test('saveChanges uses correct MIME type for different extensions', () async {
      when(() => mockMediaRepo.getMediaForEntity(any(), any())).thenAnswer((_) async => []);
      await controller.loadJobMedia();

      // Add webp and jpg images
      controller.addLocalImages(['test.webp', 'test.jpg']);

      // Mock upload
      when(() => mockMediaRepo.uploadMedia(
        entityType: any(named: 'entityType'),
        entityId: any(named: 'entityId'),
        file: any(named: 'file'),
        fileName: any(named: 'fileName'),
        contentType: any(named: 'contentType'),
      )).thenAnswer((_) async => MediaFile(
        id: 'm', ownerId: 'o', entityType: MediaEntityType.job,
        entityId: 'j', objectKey: 'k', url: 'u', mimeType: 'image/webp', sizeBytes: 10
      ));

      when(() => mockJobRepo.updateJob(any(), any())).thenAnswer((_) async => initialJob);

      await controller.saveChanges(title: 'T');

      // Verify MIME type for webp
      verify(() => mockMediaRepo.uploadMedia(
        entityType: any(named: 'entityType'),
        entityId: any(named: 'entityId'),
        file: any(named: 'file'),
        fileName: 'test.webp',
        contentType: 'image/webp',
      )).called(1);

      // Verify MIME type for jpg
      verify(() => mockMediaRepo.uploadMedia(
        entityType: any(named: 'entityType'),
        entityId: any(named: 'entityId'),
        file: any(named: 'file'),
        fileName: 'test.jpg',
        contentType: 'image/jpeg',
      )).called(1);
    });
  });
}
