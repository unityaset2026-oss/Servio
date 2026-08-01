import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/utils/non_blocking_error_logger.dart';
import '../../../auth/domain/user_role.dart';
import '../../../media/data/media_repository.dart';
import '../../../media/domain/media_entity_type.dart';
import '../../data/profile_repository.dart';
import '../../domain/profile.dart';
import '../../domain/profile_draft.dart';
import '../../domain/profile_failure.dart';
import '../../domain/profile_setup_step.dart';
import '../../domain/provider_document.dart';
import '../../domain/provider_verification_status.dart';
import '../../domain/provider_profile_draft.dart';
import 'profile_providers.dart';

enum AccountType { individual, provider }

class ProfileSetupState {
  const ProfileSetupState({
    this.selectedRole = UserRole.customer,
    this.accountType = AccountType.individual,
    this.currentStep = ProfileSetupStep.personalInfo,
    this.customerDraft,
    this.providerDraft,
    this.providerProfileId,
    this.isSubmitting = false,
    this.failure,
    this.isCompleted = false,
    this.providerVerificationStatus,
    this.verificationNote,
    this.isStatusLoading = false,
    this.uploadedDocuments = const <String, ProviderDocument>{},
    this.isUploadingDocument = false,
    this.isUploadingAvatar = false,
    this.acceptedKvkk = false,
    this.acceptedAgreement = false,
  });

  final UserRole selectedRole;
  final AccountType accountType;
  final ProfileSetupStep currentStep;
  final ProfileDraft? customerDraft;
  final ProviderProfileDraft? providerDraft;
  final String? providerProfileId;
  final bool isSubmitting;
  final ProfileFailure? failure;
  final bool isCompleted;
  final ProviderVerificationStatus? providerVerificationStatus;
  final String? verificationNote;
  final bool isStatusLoading;
  final Map<String, ProviderDocument> uploadedDocuments;
  final bool isUploadingDocument;
  final bool isUploadingAvatar;
  final bool acceptedKvkk;
  final bool acceptedAgreement;

  ProfileSetupState copyWith({
    UserRole? selectedRole,
    AccountType? accountType,
    ProfileSetupStep? currentStep,
    ProfileDraft? customerDraft,
    ProviderProfileDraft? providerDraft,
    String? providerProfileId,
    bool clearProviderProfileId = false,
    bool? isSubmitting,
    ProfileFailure? failure,
    bool clearFailure = false,
    bool? isCompleted,
    ProviderVerificationStatus? providerVerificationStatus,
    bool clearProviderVerificationStatus = false,
    String? verificationNote,
    bool clearVerificationNote = false,
    bool? isStatusLoading,
    Map<String, ProviderDocument>? uploadedDocuments,
    bool? isUploadingDocument,
    bool? isUploadingAvatar,
    bool? acceptedKvkk,
    bool? acceptedAgreement,
  }) {
    return ProfileSetupState(
      selectedRole: selectedRole ?? this.selectedRole,
      accountType: accountType ?? this.accountType,
      currentStep: currentStep ?? this.currentStep,
      customerDraft: customerDraft ?? this.customerDraft,
      providerDraft: providerDraft ?? this.providerDraft,
      providerProfileId: clearProviderProfileId
          ? null
          : providerProfileId ?? this.providerProfileId,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : failure ?? this.failure,
      isCompleted: isCompleted ?? this.isCompleted,
      providerVerificationStatus: clearProviderVerificationStatus
          ? null
          : providerVerificationStatus ?? this.providerVerificationStatus,
      verificationNote: clearVerificationNote
          ? null
          : verificationNote ?? this.verificationNote,
      isStatusLoading: isStatusLoading ?? this.isStatusLoading,
      uploadedDocuments: uploadedDocuments ?? this.uploadedDocuments,
      isUploadingDocument: isUploadingDocument ?? this.isUploadingDocument,
      isUploadingAvatar: isUploadingAvatar ?? this.isUploadingAvatar,
      acceptedKvkk: acceptedKvkk ?? this.acceptedKvkk,
      acceptedAgreement: acceptedAgreement ?? this.acceptedAgreement,
    );
  }
}

class ProfileSetupController extends StateNotifier<ProfileSetupState> {
  ProfileSetupController(this._repository, this._mediaRepository)
    : super(const ProfileSetupState());

  final ProfileRepository _repository;
  final MediaRepository _mediaRepository;
  Future<void>? _pendingProfileStatusLoad;
  String? _pendingProfileStatusUserId;
  UserRole? _pendingProfileStatusRole;

  void acceptConsents({required bool kvkk, required bool agreement}) {
    state = state.copyWith(acceptedKvkk: kvkk, acceptedAgreement: agreement);
  }

  void selectAccountType(AccountType type) {
    final role = type == AccountType.provider
        ? UserRole.provider
        : UserRole.customer;
    state = state.copyWith(
      accountType: type,
      selectedRole: role,
      clearFailure: true,
    );
  }

  void selectRole(UserRole role) {
    state = state.copyWith(selectedRole: role, clearFailure: true);
  }

  void updateCustomerDraft(ProfileDraft draft) {
    state = state.copyWith(customerDraft: draft);
  }

  void updateProviderDraft(ProviderProfileDraft draft) {
    state = state.copyWith(providerDraft: draft);
  }

  Future<String?> uploadSetupAvatar({
    required String entityId,
    required File file,
    required String fileName,
    required String contentType,
  }) async {
    state = state.copyWith(isUploadingAvatar: true, clearFailure: true);
    try {
      final mediaFile = await _mediaRepository.uploadMedia(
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
        failure: ProfileFailure.validation('Profil fotoğrafı yüklenemedi: $e'),
      );
      return null;
    }
  }

  Future<void> uploadDocument({
    required String providerProfileId,
    required String documentTypeId,
    required File file,
  }) async {
    state = state.copyWith(isUploadingDocument: true, clearFailure: true);
    String? uploadedObjectKey;
    try {
      final resolvedProviderProfileId = await _resolveProviderProfileId(
        fallbackProviderProfileId: providerProfileId,
      );
      if (resolvedProviderProfileId == null) {
        throw const ProfileFailure.validation(
          'Hizmet veren profili bulunamadı. Lütfen bilgilerinizi tekrar kontrol edin.',
        );
      }

      final fileName = p.basename(file.path);
      final contentType = lookupMimeType(file.path) ?? 'application/pdf';

      final mediaFile = await _mediaRepository.uploadMedia(
        entityType: MediaEntityType.providerDocument,
        entityId: resolvedProviderProfileId,
        file: file,
        fileName: fileName,
        contentType: contentType,
      );
      uploadedObjectKey = mediaFile.objectKey;

      final result = await _repository.uploadProviderDocument(
        providerId: resolvedProviderProfileId,
        documentTypeId: documentTypeId,
        fileUrl: mediaFile.url,
      );

      await result.when(
        success: (document) async {
          final updatedDocs = Map<String, ProviderDocument>.from(
            state.uploadedDocuments,
          );
          updatedDocs[documentTypeId] = document;
          state = state.copyWith(
            providerProfileId: resolvedProviderProfileId,
            uploadedDocuments: updatedDocs,
            isUploadingDocument: false,
          );
        },
        failure: (failure) async {
          if (uploadedObjectKey != null) {
            try {
              await _mediaRepository.deleteMedia(uploadedObjectKey);
              await _mediaRepository.deleteMediaFileRecord(uploadedObjectKey);
            } catch (error) {
              logNonBlockingError(
                'ProfileSetup: provider document cleanup failed',
                error,
              );
            }
          }
          state = state.copyWith(isUploadingDocument: false, failure: failure);
        },
      );
    } catch (e) {
      if (uploadedObjectKey != null) {
        try {
          await _mediaRepository.deleteMedia(uploadedObjectKey);
          await _mediaRepository.deleteMediaFileRecord(uploadedObjectKey);
        } catch (error) {
          logNonBlockingError(
            'ProfileSetup: provider document rollback cleanup failed',
            error,
          );
        }
      }
      state = state.copyWith(
        isUploadingDocument: false,
        failure: ProfileFailure.validation(e.toString()),
      );
    }
  }

  Future<String?> _resolveProviderProfileId({
    required String fallbackProviderProfileId,
  }) async {
    final userId = state.providerDraft?.userId;
    if (userId == null || userId.isEmpty) {
      return fallbackProviderProfileId;
    }

    final result = await _repository.getProviderProfileByUserId(userId);
    return result.when(
      success: (profile) => profile?.id ?? fallbackProviderProfileId,
      failure: (_) => fallbackProviderProfileId,
    );
  }

  Future<void> nextStep() async {
    if (state.selectedRole != UserRole.provider) return;
    final steps = ProfileSetupStep.values;
    final currentIndex = steps.indexOf(state.currentStep);
    if (currentIndex < steps.length - 1) {
      final nextStep = steps[currentIndex + 1];

      // If moving to documents step, ensure provider profile exists
      if (nextStep == ProfileSetupStep.documents &&
          state.providerProfileId == null) {
        final success = await _initializeProviderProfile();
        if (!success) return; // Stay on current step if initialization fails
      }

      state = state.copyWith(currentStep: nextStep);
    }
  }

  Future<bool> _initializeProviderProfile() async {
    final draft = state.providerDraft;
    if (draft == null) return false;

    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final result = await _repository.upsertProviderProfile(
      draft,
      isCompleted: false, // Don't mark profile as completed yet
    );

    return result.when(
      success: (profile) {
        state = state.copyWith(
          isSubmitting: false,
          providerProfileId: profile.id,
        );
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  void previousStep() {
    if (state.selectedRole != UserRole.provider) return;
    final steps = ProfileSetupStep.values;
    final currentIndex = steps.indexOf(state.currentStep);
    if (currentIndex > 0) {
      state = state.copyWith(currentStep: steps[currentIndex - 1]);
    }
  }

  void clearFailure() {
    state = state.copyWith(clearFailure: true);
  }

  Future<void> loadProfileSetupStatus({
    required String userId,
    required UserRole role,
  }) {
    final pendingLoad = _pendingProfileStatusLoad;
    if (pendingLoad != null &&
        _pendingProfileStatusUserId == userId &&
        _pendingProfileStatusRole == role) {
      return pendingLoad;
    }

    final future = _loadProfileSetupStatus(userId: userId, role: role);
    _pendingProfileStatusLoad = future;
    _pendingProfileStatusUserId = userId;
    _pendingProfileStatusRole = role;
    future.whenComplete(() {
      if (identical(_pendingProfileStatusLoad, future)) {
        _pendingProfileStatusLoad = null;
        _pendingProfileStatusUserId = null;
        _pendingProfileStatusRole = null;
      }
    });

    return future;
  }

  Future<void> _loadProfileSetupStatus({
    required String userId,
    required UserRole role,
  }) async {
    state = state.copyWith(
      selectedRole: role,
      clearFailure: true,
      isStatusLoading: true,
    );

    final profileResult = await _repository.getCurrentProfile(userId);
    await profileResult.when(
      success: (profile) async {
        if (profile == null) {
          state = state.copyWith(
            isCompleted: false,
            isStatusLoading: false,
            clearProviderVerificationStatus: true,
            clearVerificationNote: true,
          );
          return;
        }

        final effectiveRole = profile.role;
        final effectiveAccountType = _accountTypeForProfile(
          effectiveRole,
          profile.customerType,
        );
        final hasCompletedProfile =
            profile.isProfileCompleted || _hasLegacyCompletedProfile(profile);

        if (effectiveRole != UserRole.provider && !hasCompletedProfile) {
          state = state.copyWith(
            selectedRole: effectiveRole,
            accountType: effectiveAccountType,
            isCompleted: false,
            isStatusLoading: false,
            clearProviderVerificationStatus: true,
            clearVerificationNote: true,
          );
          return;
        }

        if (effectiveRole != UserRole.provider) {
          state = state.copyWith(
            selectedRole: effectiveRole,
            accountType: effectiveAccountType,
            isCompleted: true,
            isStatusLoading: false,
            clearProviderVerificationStatus: true,
            clearVerificationNote: true,
          );
          return;
        }

        final providerResult = await _repository.getProviderProfileByUserId(
          userId,
        );
        providerResult.when(
          success: (providerProfile) {
            if (providerProfile == null && !hasCompletedProfile) {
              state = state.copyWith(
                selectedRole: effectiveRole,
                accountType: effectiveAccountType,
                providerProfileId: null,
                isCompleted: false,
                isStatusLoading: false,
                clearProviderVerificationStatus: true,
                clearVerificationNote: true,
              );
              return;
            }

            state = state.copyWith(
              selectedRole: effectiveRole,
              accountType: effectiveAccountType,
              providerProfileId: providerProfile?.id,
              isCompleted:
                  providerProfile?.verificationStatus.isApproved ?? false,
              isStatusLoading: false,
              providerVerificationStatus: providerProfile?.verificationStatus,
              clearProviderVerificationStatus: providerProfile == null,
              verificationNote: providerProfile?.verificationNote,
              clearVerificationNote: providerProfile?.verificationNote == null,
            );
          },
          failure: (failure) {
            state = state.copyWith(
              failure: failure,
              isCompleted: false,
              isStatusLoading: false,
            );
          },
        );
      },
      failure: (failure) async {
        if (failure.type == ProfileFailureType.notConfigured) {
          state = state.copyWith(isCompleted: false, isStatusLoading: false);
          return;
        }
        state = state.copyWith(
          failure: failure,
          isCompleted: false,
          isStatusLoading: false,
        );
      },
    );
  }

  Future<bool> submitCustomerProfile() async {
    final draft = state.customerDraft;
    if (draft == null) return false;

    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final result = await _repository.upsertProfile(draft);
    return result.when(
      success: (profile) async {
        await _repository.saveLegalConsents(
          userId: draft.userId,
          acceptedKvkk: state.acceptedKvkk,
          acceptedAgreement: state.acceptedAgreement,
          acceptedMarketing: false,
        );
        state = state.copyWith(
          isSubmitting: false,
          isCompleted: true,
          clearProviderVerificationStatus: true,
          clearVerificationNote: true,
        );
        await HiveCacheStore.clearByPrefix(CachePolicy.prefixProfile);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  Future<bool> submitProviderProfile() async {
    final draft = state.providerDraft;
    if (draft == null) return false;

    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final result = await _repository.upsertProviderProfile(draft);
    return result.when(
      success: (profile) async {
        await _repository.saveLegalConsents(
          userId: draft.userId,
          acceptedKvkk: state.acceptedKvkk,
          acceptedAgreement: state.acceptedAgreement,
          acceptedMarketing: false,
        );
        state = state.copyWith(
          isSubmitting: false,
          isCompleted: false,
          providerVerificationStatus: ProviderVerificationStatus.pending,
          clearVerificationNote: true,
        );
        await HiveCacheStore.clearByPrefix(CachePolicy.prefixProfile);
        await HiveCacheStore.clearByPrefix(CachePolicy.prefixProviderProfile);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }
}

bool _hasLegacyCompletedProfile(Profile profile) {
  return (profile.city != null && profile.city!.trim().isNotEmpty) ||
      (profile.district != null && profile.district!.trim().isNotEmpty) ||
      (profile.address != null && profile.address!.trim().isNotEmpty) ||
      profile.preferredCategoryIds.isNotEmpty;
}

AccountType _accountTypeForProfile(UserRole role, String? customerType) {
  if (role == UserRole.provider) return AccountType.provider;
  return AccountType.individual;
}

final profileSetupControllerProvider =
    StateNotifierProvider<ProfileSetupController, ProfileSetupState>((ref) {
      return ProfileSetupController(
        ref.watch(profileRepositoryProvider),
        ref.watch(mediaRepositoryProvider),
      );
    });
