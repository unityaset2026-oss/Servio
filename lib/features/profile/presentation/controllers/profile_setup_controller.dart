import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/user_role.dart';
import '../../data/profile_repository.dart';
import '../../domain/profile_draft.dart';
import '../../domain/profile_failure.dart';
import '../../domain/profile_setup_step.dart';
import '../../domain/provider_profile_draft.dart';
import 'profile_providers.dart';

enum AccountType { individual, corporate, provider }

class ProfileSetupState {
  const ProfileSetupState({
    this.selectedRole = UserRole.customer,
    this.accountType = AccountType.individual,
    this.currentStep = ProfileSetupStep.personalInfo,
    this.customerDraft,
    this.providerDraft,
    this.isSubmitting = false,
    this.failure,
    this.isCompleted = false,
  });

  final UserRole selectedRole;
  final AccountType accountType;
  final ProfileSetupStep currentStep;
  final ProfileDraft? customerDraft;
  final ProviderProfileDraft? providerDraft;
  final bool isSubmitting;
  final ProfileFailure? failure;
  final bool isCompleted;

  ProfileSetupState copyWith({
    UserRole? selectedRole,
    AccountType? accountType,
    ProfileSetupStep? currentStep,
    ProfileDraft? customerDraft,
    ProviderProfileDraft? providerDraft,
    bool? isSubmitting,
    ProfileFailure? failure,
    bool clearFailure = false,
    bool? isCompleted,
  }) {
    return ProfileSetupState(
      selectedRole: selectedRole ?? this.selectedRole,
      accountType: accountType ?? this.accountType,
      currentStep: currentStep ?? this.currentStep,
      customerDraft: customerDraft ?? this.customerDraft,
      providerDraft: providerDraft ?? this.providerDraft,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : failure ?? this.failure,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class ProfileSetupController extends StateNotifier<ProfileSetupState> {
  ProfileSetupController(this._repository)
      : super(const ProfileSetupState());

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

  Future<bool> submitCustomerProfile() async {
    final draft = state.customerDraft;
    if (draft == null) return false;

    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final result = await _repository.upsertProfile(draft);
    return result.when(
      success: (_) {
        state = state.copyWith(isSubmitting: false, isCompleted: true);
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
      success: (_) {
        state = state.copyWith(isSubmitting: false, isCompleted: true);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }
}

final profileSetupControllerProvider =
    StateNotifierProvider<ProfileSetupController, ProfileSetupState>((ref) {
  return ProfileSetupController(ref.watch(profileRepositoryProvider));
});
