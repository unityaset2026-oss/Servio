import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/config/r2_config.dart';
import '../../../../core/errors/repository_exception.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../../../core/utils/non_blocking_error_logger.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../media/data/media_repository.dart';
import '../../../media/domain/media_entity_type.dart';
import '../../../media/domain/media_file.dart';
import '../../../offers/data/offer_repository.dart';
import '../../../offers/domain/offer.dart';
import '../../../offers/presentation/controllers/offer_providers.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../data/job_repository.dart';
import '../../domain/job.dart';
import '../../domain/editable_job_image.dart';
import '../controllers/job_providers.dart';

class JobDetailState {
  final Job job;
  final bool isEditing;
  final bool isSaving;
  final bool isDeleting;
  final AsyncControllerState<List<Offer>> offers;
  final RepositoryException? failure;
  final List<EditableJobImage> images;
  final bool isMediaLoading;

  JobDetailState({
    required this.job,
    this.isEditing = false,
    this.isSaving = false,
    this.isDeleting = false,
    this.offers = const AsyncControllerState(),
    this.failure,
    this.images = const [],
    this.isMediaLoading = false,
  });

  JobDetailState copyWith({
    Job? job,
    bool? isEditing,
    bool? isSaving,
    bool? isDeleting,
    AsyncControllerState<List<Offer>>? offers,
    RepositoryException? failure,
    bool clearFailure = false,
    List<EditableJobImage>? images,
    bool? isMediaLoading,
  }) {
    return JobDetailState(
      job: job ?? this.job,
      isEditing: isEditing ?? this.isEditing,
      isSaving: isSaving ?? this.isSaving,
      isDeleting: isDeleting ?? this.isDeleting,
      offers: offers ?? this.offers,
      failure: clearFailure ? null : failure ?? this.failure,
      images: images ?? this.images,
      isMediaLoading: isMediaLoading ?? this.isMediaLoading,
    );
  }
}

class JobDetailController extends StateNotifier<JobDetailState> {
  JobDetailController({
    required JobRepository jobRepository,
    required OfferRepository offerRepository,
    required MediaRepository mediaRepository,
    required Ref ref,
    required Job initialJob,
    String? publicBaseUrl,
  }) : _jobRepository = jobRepository,
       _offerRepository = offerRepository,
       _mediaRepository = mediaRepository,
       _ref = ref,
       _publicBaseUrl = publicBaseUrl ?? R2Config.publicBaseUrl,
       super(JobDetailState(job: initialJob));

  final JobRepository _jobRepository;
  final OfferRepository _offerRepository;
  final MediaRepository _mediaRepository;
  final Ref _ref;
  final String _publicBaseUrl;

  Future<void> loadJob() async {
    try {
      final fresh = await _jobRepository.getJob(state.job.id);
      if (fresh != null) {
        state = state.copyWith(job: fresh);
      }
    } catch (e) {
      state = state.copyWith(failure: repositoryExceptionFromObject(e));
    }
  }

  Future<void> loadOffers() async {
    state = state.copyWith(
      offers: state.offers.copyWith(isLoading: true, clearError: true),
    );
    try {
      final offers = await _offerRepository.getOffersForJob(state.job.id);
      state = state.copyWith(
        offers: state.offers.copyWith(isLoading: false, data: offers),
      );
    } catch (e) {
      state = state.copyWith(
        offers: state.offers.copyWith(
          isLoading: false,
          error: repositoryExceptionFromObject(e),
        ),
      );
    }
  }

  Future<void> loadJobMedia() async {
    state = state.copyWith(isMediaLoading: true);
    try {
      final mediaFiles = await _mediaRepository.getMediaForEntity(
        MediaEntityType.job,
        state.job.id,
      );

      final images = state.job.imageUrls.map((url) {
        final mediaFile = mediaFiles.cast<MediaFile?>().firstWhere(
          (m) => m!.url == url,
          orElse: () => null,
        );
        return EditableJobImage(
          id: mediaFile?.id ?? url,
          sourceType: EditableJobImageSource.remote,
          url: url,
          objectKey: mediaFile?.objectKey ?? _tryExtractObjectKey(url),
        );
      }).toList();

      state = state.copyWith(images: images, isMediaLoading: false);
    } catch (e) {
      state = state.copyWith(isMediaLoading: false);
    }
  }

  String? _tryExtractObjectKey(String url) {
    if (_publicBaseUrl.isEmpty) return null;

    if (url.startsWith(_publicBaseUrl)) {
      var key = url.substring(_publicBaseUrl.length);
      if (key.startsWith('/')) {
        key = key.substring(1);
      }
      return key.isNotEmpty ? key : null;
    }
    return null;
  }

  void startEdit() {
    state = state.copyWith(isEditing: true);
    loadJobMedia();
  }

  void cancelEdit() {
    state = state.copyWith(isEditing: false, images: []);
  }

  void addLocalImages(List<String> paths) {
    final newImages = paths.map((path) {
      return EditableJobImage(
        id: DateTime.now().microsecondsSinceEpoch.toString() + path,
        sourceType: EditableJobImageSource.local,
        localPath: path,
      );
    }).toList();

    final totalCount =
        state.images.where((img) => !img.isMarkedForDeletion).length +
        newImages.length;

    if (totalCount > 5) {
      state = state.copyWith(
        failure: const RepositoryException(
          RepositoryFailureType.validation,
          'En fazla 5 fotoğraf ekleyebilirsiniz.',
        ),
      );
      return;
    }

    state = state.copyWith(images: [...state.images, ...newImages]);
  }

  void markImageForRemoval(String imageId) {
    final updatedImages = state.images.map((img) {
      if (img.id == imageId) {
        return img.copyWith(isMarkedForDeletion: !img.isMarkedForDeletion);
      }
      return img;
    }).toList();
    state = state.copyWith(images: updatedImages);
  }

  void removeImage(String imageId) {
    final updatedImages = state.images
        .where((img) => img.id != imageId)
        .toList();
    state = state.copyWith(images: updatedImages);
  }

  Future<bool> saveChanges({required String title, String? description}) async {
    state = state.copyWith(isSaving: true, clearFailure: true);
    final uploadedObjectKeys = <String>[];

    try {
      // 1. Identify images to keep and new images to upload
      final keptRemoteImages = state.images
          .where(
            (img) =>
                img.sourceType == EditableJobImageSource.remote &&
                !img.isMarkedForDeletion,
          )
          .toList();

      final localImagesToUpload = state.images
          .where((img) => img.sourceType == EditableJobImageSource.local)
          .toList();

      // 2. Upload new images
      final newImageUrls = <String>[];
      for (final localImg in localImagesToUpload) {
        final file = File(localImg.localPath!);
        final fileName = p.basename(localImg.localPath!);
        final contentType = lookupMimeType(localImg.localPath!) ?? 'image/jpeg';

        final mediaFile = await _mediaRepository.uploadMedia(
          entityType: MediaEntityType.job,
          entityId: state.job.id,
          file: file,
          fileName: fileName,
          contentType: contentType,
        );
        newImageUrls.add(mediaFile.url);
        uploadedObjectKeys.add(mediaFile.objectKey);
      }

      // 3. Prepare final image_urls
      final finalImageUrls = [
        ...keptRemoteImages.map((img) => img.url!),
        ...newImageUrls,
      ];

      // 4. Update Job
      final updated = await _jobRepository.updateJob(state.job.id, {
        'title': title.trim(),
        'description': description?.trim().isEmpty ?? true
            ? null
            : description!.trim(),
        'image_urls': finalImageUrls,
      });

      // 5. Cleanup deleted remote images
      final imagesToDelete = state.images
          .where(
            (img) =>
                img.sourceType == EditableJobImageSource.remote &&
                img.isMarkedForDeletion &&
                img.objectKey != null,
          )
          .toList();

      for (final img in imagesToDelete) {
        try {
          await _mediaRepository.deleteMedia(img.objectKey!);
          await _mediaRepository.deleteMediaFileRecord(img.objectKey!);
        } catch (error) {
          logNonBlockingError('JobDetail: deleted image cleanup failed', error);
        }
      }

      state = state.copyWith(job: updated, isEditing: false, isSaving: false);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixJobs);
      return true;
    } catch (e) {
      // Rollback: delete newly uploaded objects if job update failed
      for (final key in uploadedObjectKeys) {
        try {
          await _mediaRepository.deleteMedia(key);
          await _mediaRepository.deleteMediaFileRecord(key);
        } catch (error) {
          logNonBlockingError(
            'JobDetail: uploaded image rollback cleanup failed',
            error,
          );
        }
      }

      state = state.copyWith(
        isSaving: false,
        failure: repositoryExceptionFromObject(e),
      );
      return false;
    }
  }

  Future<bool> deleteJob() async {
    state = state.copyWith(isDeleting: true, clearFailure: true);
    try {
      await _jobRepository.deleteJob(state.job.id);
      _invalidateProfileStats();
      _ref.invalidate(jobControllerProvider);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixJobs);
      return true;
    } catch (e) {
      state = state.copyWith(
        isDeleting: false,
        failure: repositoryExceptionFromObject(e),
      );
      return false;
    }
  }

  void _invalidateProfileStats() {
    final auth = _ref.read(authControllerProvider);
    final userId = auth.session?.user.id;
    if (userId != null) {
      _ref.invalidate(profileViewProvider(userId));
    }
  }
}

final jobDetailControllerProvider = StateNotifierProvider.autoDispose
    .family<JobDetailController, JobDetailState, Job>((ref, job) {
      return JobDetailController(
        jobRepository: ref.watch(jobRepositoryProvider),
        offerRepository: ref.watch(offerRepositoryProvider),
        mediaRepository: ref.watch(mediaRepositoryProvider),
        ref: ref,
        initialJob: job,
      );
    });
