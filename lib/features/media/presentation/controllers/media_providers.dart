import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/supabase_provider.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/media_repository.dart';
import '../../domain/media_entity_type.dart';
import '../../domain/media_file.dart';

final mediaRepositoryProvider = Provider<MediaRepository>((ref) {
  return MediaRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(r2UploadServiceProvider),
  );
});

final mediaControllerProvider =
    StateNotifierProvider<MediaController, MediaControllerState>((ref) {
      return MediaController(ref.watch(mediaRepositoryProvider));
    });

class MediaControllerState {
  const MediaControllerState({
    this.isLoading = false,
    this.signedUploadUrl,
    this.mediaFile,
    this.error,
  });

  final bool isLoading;
  final Map<String, dynamic>? signedUploadUrl;
  final MediaFile? mediaFile;
  final Object? error;

  MediaControllerState copyWith({
    bool? isLoading,
    Map<String, dynamic>? signedUploadUrl,
    bool clearSignedUploadUrl = false,
    MediaFile? mediaFile,
    bool clearMediaFile = false,
    Object? error,
    bool clearError = false,
  }) {
    return MediaControllerState(
      isLoading: isLoading ?? this.isLoading,
      signedUploadUrl: clearSignedUploadUrl
          ? null
          : signedUploadUrl ?? this.signedUploadUrl,
      mediaFile: clearMediaFile ? null : mediaFile ?? this.mediaFile,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class MediaController extends StateNotifier<MediaControllerState> {
  MediaController(this._repository) : super(const MediaControllerState());

  final MediaRepository _repository;

  Future<Map<String, dynamic>?> createSignedUploadUrl({
    required MediaEntityType entityType,
    required String entityId,
    required String fileName,
    required String contentType,
    required int sizeBytes,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final signedUploadUrl = await _repository.createSignedUploadUrl(
        entityType: entityType,
        entityId: entityId,
        fileName: fileName,
        contentType: contentType,
        sizeBytes: sizeBytes,
      );
      state = state.copyWith(
        isLoading: false,
        signedUploadUrl: signedUploadUrl,
      );
      return signedUploadUrl;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
      return null;
    }
  }

  Future<MediaFile?> saveMetadata(MediaFile mediaFile) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final savedFile = await _repository.saveMetadata(mediaFile);
      state = state.copyWith(isLoading: false, mediaFile: savedFile);
      return savedFile;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
      return null;
    }
  }

  Future<bool> deleteMedia(String objectKey) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.deleteMedia(objectKey);
      state = state.copyWith(isLoading: false, clearMediaFile: true);
      return true;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
      return false;
    }
  }
}
