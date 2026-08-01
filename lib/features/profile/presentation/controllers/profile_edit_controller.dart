import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../media/data/media_repository.dart';
import '../../../media/domain/media_entity_type.dart';
import '../../data/profile_repository.dart';
import '../../domain/profile.dart';
import '../../domain/profile_draft.dart';
import '../../domain/profile_failure.dart';
import 'profile_providers.dart';

class ProfileEditState {
  const ProfileEditState({
    this.isUploadingAvatar = false,
    this.isSaving = false,
    this.error,
  });

  final bool isUploadingAvatar;
  final bool isSaving;
  final ProfileFailure? error;

  ProfileEditState copyWith({
    bool? isUploadingAvatar,
    bool? isSaving,
    ProfileFailure? error,
    bool clearError = false,
  }) {
    return ProfileEditState(
      isUploadingAvatar: isUploadingAvatar ?? this.isUploadingAvatar,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class ProfileEditController extends StateNotifier<ProfileEditState> {
  ProfileEditController(this._profileRepo, this._mediaRepo)
    : super(const ProfileEditState());

  final ProfileRepository _profileRepo;
  final MediaRepository _mediaRepo;

  Future<String?> uploadAvatar({
    required String entityId,
    required File file,
    required String fileName,
    required String contentType,
  }) async {
    state = state.copyWith(isUploadingAvatar: true, clearError: true);
    try {
      final mediaFile = await _mediaRepo.uploadMedia(
        entityType: MediaEntityType.avatar,
        entityId: entityId,
        file: file,
        fileName: fileName,
        contentType: contentType,
      );
      state = state.copyWith(isUploadingAvatar: false);
      return mediaFile.url;
    } catch (e) {
      state = state.copyWith(
        isUploadingAvatar: false,
        error: ProfileFailure.validation('Avatar yüklenemedi: $e'),
      );
      return null;
    }
  }

  Future<Profile?> saveProfile({required ProfileDraft draft}) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final result = await _profileRepo.upsertProfile(draft);
      return result.when(
        success: (profile) {
          state = state.copyWith(isSaving: false);
          return profile;
        },
        failure: (failure) {
          state = state.copyWith(isSaving: false, error: failure);
          return null;
        },
      );
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: ProfileFailure.validation(e.toString()),
      );
      return null;
    }
  }
}

final profileEditControllerProvider =
    StateNotifierProvider.autoDispose<
      ProfileEditController,
      ProfileEditState
    >((ref) {
      return ProfileEditController(
        ref.watch(profileRepositoryProvider),
        ref.watch(mediaRepositoryProvider),
      );
    });
