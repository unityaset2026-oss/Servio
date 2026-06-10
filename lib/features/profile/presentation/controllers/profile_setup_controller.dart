import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/user_role.dart';
import '../../data/profile_repository.dart';
import '../../domain/corporate_profile_draft.dart';
import '../../domain/profile_draft.dart';
import '../../domain/profile_failure.dart';
import '../../domain/profile_setup_step.dart';
import '../../domain/provider_verification_status.dart';
import '../../domain/provider_profile_draft.dart';
import 'profile_providers.dart';

enum AccountType { individual, corporate, provider }

class ProfileSetupState {
  const ProfileSetupState({
    this.selectedRole = UserRole.customer,
    this.accountType = AccountType.individual,
    this.currentStep = ProfileSetupStep.personalInfo,
    this.customerDraft,
    this.corporateDraft,
    this.providerDraft,
    this.isSubmitting = false,
    this.failure,
    this.isCompleted = false,
    this.providerVerificationStatus,
    this.verificationNote,
    this.isStatusLoading = false,
  });

  final UserRole selectedRole;
  final AccountType accountType;
  final ProfileSetupStep currentStep;
  final ProfileDraft? customerDraft;
  final CorporateProfileDraft? corporateDraft;
  final ProviderProfileDraft? providerDraft;
  final bool isSubmitting;
  final ProfileFailure? failure;
  final bool isCompleted;
  final ProviderVerificationStatus? providerVerificationStatus;
  final String? verificationNote;
  final bool isStatusLoading;

  ProfileSetupState copyWith({
    UserRole? selectedRole,
    AccountType? accountType,
    ProfileSetupStep? currentStep,
    ProfileDraft? customerDraft,
    CorporateProfileDraft? corporateDraft,
    bool clearCorporateDraft = false,
    ProviderProfileDraft? providerDraft,
    bool? isSubmitting,
    ProfileFailure? failure,
    bool clearFailure = false,
    bool? isCompleted,
    ProviderVerificationStatus? providerVerificationStatus,
    bool clearProviderVerificationStatus = false,
    String? verificationNote,
    bool clearVerificationNote = false,
    bool? isStatusLoading,
  }) {
    return ProfileSetupState(
      selectedRole: selectedRole ?? this.selectedRole,
      accountType: accountType ?? this.accountType,
      currentStep: currentStep ?? this.currentStep,
      customerDraft: customerDraft ?? this.customerDraft,
      corporateDraft: clearCorporateDraft
          ? null
          : corporateDraft ?? this.corporateDraft,
      providerDraft: providerDraft ?? this.providerDraft,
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
    );
  }
}

class ProfileSetupController extends StateNotifier<ProfileSetupState> {
  ProfileSetupController(this._repository) : super(const ProfileSetupState());

  final ProfileRepository _repository;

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

  void updateCorporateDraft(CorporateProfileDraft draft) {
    state = state.copyWith(corporateDraft: draft);
  }

  void updateProviderDraft(ProviderProfileDraft draft) {
    state = state.copyWith(providerDraft: draft);
  }

  void nextStep() {
    if (state.selectedRole != UserRole.provider) return;
    final steps = ProfileSetupStep.values;
    final currentIndex = steps.indexOf(state.currentStep);
    if (currentIndex < steps.length - 1) {
      state = state.copyWith(currentStep: steps[currentIndex + 1]);
    }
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

        if (!profile.isProfileCompleted) {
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
            state = state.copyWith(
              selectedRole: effectiveRole,
              accountType: effectiveAccountType,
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
      success: (_) {
        state = state.copyWith(
          isSubmitting: false,
          isCompleted: true,
          clearProviderVerificationStatus: true,
          clearVerificationNote: true,
        );
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  Future<bool> submitCorporateProfile() async {
    final customerDraft = state.customerDraft;
    final corporateDraft = state.corporateDraft;
    if (customerDraft == null || corporateDraft == null) return false;

    state = state.copyWith(isSubmitting: true, clearFailure: true);

    final profileResult = await _repository.upsertProfile(
      customerDraft.copyWith(customerType: 'corporate'),
    );

    return profileResult.when(
      success: (_) async {
        final corporateResult = await _repository.upsertCorporateProfile(
          corporateDraft,
        );
        return corporateResult.when(
          success: (_) {
            state = state.copyWith(
              isSubmitting: false,
              isCompleted: true,
              clearProviderVerificationStatus: true,
              clearVerificationNote: true,
            );
            return true;
          },
          failure: (failure) {
            state = state.copyWith(isSubmitting: false, failure: failure);
            return false;
          },
        );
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
      success: (_) {
        state = state.copyWith(
          isSubmitting: false,
          isCompleted: false,
          providerVerificationStatus: ProviderVerificationStatus.pending,
          clearVerificationNote: true,
        );
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }
}

AccountType _accountTypeForProfile(UserRole role, String? customerType) {
  if (role == UserRole.provider) return AccountType.provider;
  if (customerType == 'corporate') return AccountType.corporate;
  return AccountType.individual;
}

final profileSetupControllerProvider =
    StateNotifierProvider<ProfileSetupController, ProfileSetupState>((ref) {
      return ProfileSetupController(ref.watch(profileRepositoryProvider));
    });
