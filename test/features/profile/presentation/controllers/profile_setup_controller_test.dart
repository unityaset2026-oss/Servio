import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/profile/data/profile_repository.dart';
import 'package:servio/features/profile/domain/corporate_profile.dart';
import 'package:servio/features/profile/domain/corporate_profile_draft.dart';
import 'package:servio/features/profile/domain/profile.dart';
import 'package:servio/features/profile/domain/profile_draft.dart';
import 'package:servio/features/profile/domain/profile_failure.dart';
import 'package:servio/features/profile/domain/profile_result.dart';
import 'package:servio/features/profile/domain/profile_setup_step.dart';
import 'package:servio/features/profile/domain/profile_stats.dart';
import 'package:servio/features/profile/domain/provider_document.dart';
import 'package:servio/features/profile/domain/provider_payment_details.dart';
import 'package:servio/features/profile/domain/provider_verification_status.dart';
import 'package:servio/features/profile/domain/provider_profile.dart';
import 'package:servio/features/profile/domain/provider_profile_draft.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';

void main() {
  group('ProfileSetupController', () {
    test('default state uses customer role', () {
      final controller = ProfileSetupController(
        _FakeProfileRepository(
          upsertResult: const ProfileResult.failure(
            ProfileFailure.notConfigured(),
          ),
        ),
      );

      expect(controller.state.selectedRole, UserRole.customer);
      expect(controller.state.accountType, AccountType.individual);
      expect(controller.state.isSubmitting, isFalse);
      expect(controller.state.isCompleted, isFalse);
      expect(controller.state.failure, isNull);

      controller.dispose();
    });

    group('account type selection', () {
      test('selectAccountType updates role and account type', () {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
          ),
        );

        controller.selectAccountType(AccountType.provider);
        expect(controller.state.accountType, AccountType.provider);
        expect(controller.state.selectedRole, UserRole.provider);

        controller.selectAccountType(AccountType.corporate);
        expect(controller.state.accountType, AccountType.corporate);
        expect(controller.state.selectedRole, UserRole.customer);

        controller.dispose();
      });
    });

    group('customer draft', () {
      test('updateCustomerDraft stores draft', () {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
          ),
        );

        final draft = const ProfileDraft(
          userId: 'user-1',
          fullName: 'Mehmet',
          phone: '5551234567',
          city: 'Istanbul',
          district: 'Kadikoy',
        );

        controller.updateCustomerDraft(draft);
        expect(controller.state.customerDraft?.fullName, 'Mehmet');
        expect(controller.state.customerDraft?.phone, '5551234567');

        controller.dispose();
      });
    });

    group('provider draft', () {
      test('updateProviderDraft stores draft', () {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
          ),
        );

        final draft = const ProviderProfileDraft(
          userId: 'user-1',
          fullName: 'Ahmet',
          phone: '5559876543',
          title: 'Kombi Ustasi',
          city: 'Ankara',
          district: 'Cankaya',
        );

        controller.updateProviderDraft(draft);
        expect(controller.state.providerDraft?.fullName, 'Ahmet');
        expect(controller.state.providerDraft?.title, 'Kombi Ustasi');

        controller.dispose();
      });
    });

    group('provider steps', () {
      test('nextStep advances to next step', () {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
          ),
        );

        controller.selectAccountType(AccountType.provider);
        expect(controller.state.currentStep, ProfileSetupStep.personalInfo);

        controller.nextStep();
        expect(controller.state.currentStep, ProfileSetupStep.serviceAreas);

        controller.nextStep();
        expect(controller.state.currentStep, ProfileSetupStep.documents);

        controller.nextStep();
        expect(controller.state.currentStep, ProfileSetupStep.paymentInfo);

        controller.nextStep();
        expect(controller.state.currentStep, ProfileSetupStep.paymentInfo);

        controller.dispose();
      });

      test('previousStep goes back', () {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
          ),
        );

        controller.selectAccountType(AccountType.provider);
        controller.nextStep();
        controller.nextStep();
        expect(controller.state.currentStep, ProfileSetupStep.documents);

        controller.previousStep();
        expect(controller.state.currentStep, ProfileSetupStep.serviceAreas);

        controller.previousStep();
        expect(controller.state.currentStep, ProfileSetupStep.personalInfo);

        controller.previousStep();
        expect(controller.state.currentStep, ProfileSetupStep.personalInfo);

        controller.dispose();
      });

      test('nextStep does not advance for customer', () {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
          ),
        );

        controller.nextStep();
        expect(controller.state.currentStep, ProfileSetupStep.personalInfo);

        controller.dispose();
      });
    });

    group('submit', () {
      test('submitCustomerProfile stores not-configured failure', () async {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
          ),
        );

        controller.updateCustomerDraft(
          const ProfileDraft(
            userId: 'user-1',
            fullName: 'Test',
            phone: '5551234567',
            city: 'Istanbul',
            district: 'Kadikoy',
          ),
        );

        final success = await controller.submitCustomerProfile();

        expect(success, isFalse);
        expect(controller.state.isSubmitting, isFalse);
        expect(
          controller.state.failure?.type,
          ProfileFailureType.notConfigured,
        );
        expect(controller.state.isCompleted, isFalse);

        controller.dispose();
      });

      test('submitCustomerProfile marks completed on success', () async {
        final profile = Profile.fromJson({
          'id': 'user-1',
          'phone': '5551234567',
          'full_name': 'Test',
          'role': 'customer',
          'city': 'Istanbul',
          'district': 'Kadikoy',
          'is_active': true,
        });

        final controller = ProfileSetupController(
          _FakeProfileRepository(upsertResult: ProfileResult.success(profile)),
        );

        controller.updateCustomerDraft(
          const ProfileDraft(
            userId: 'user-1',
            fullName: 'Test',
            phone: '5551234567',
            city: 'Istanbul',
            district: 'Kadikoy',
          ),
        );

        final success = await controller.submitCustomerProfile();

        expect(success, isTrue);
        expect(controller.state.isSubmitting, isFalse);
        expect(controller.state.isCompleted, isTrue);

        controller.dispose();
      });

      test('submitProviderProfile stores not-configured failure', () async {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
          ),
        );

        controller.updateProviderDraft(
          const ProviderProfileDraft(
            userId: 'user-1',
            fullName: 'Test Usta',
            phone: '5551234567',
            title: 'Usta',
            city: 'Istanbul',
            district: 'Kadikoy',
          ),
        );

        final success = await controller.submitProviderProfile();

        expect(success, isFalse);
        expect(
          controller.state.failure?.type,
          ProfileFailureType.notConfigured,
        );
        expect(controller.state.isCompleted, isFalse);

        controller.dispose();
      });

      test(
        'submitProviderProfile marks application pending on success',
        () async {
          final providerProfile = ProviderProfile.fromJson({
            'id': 'provider-1',
            'profile_id': 'user-1',
            'category_id': 'category-1',
            'title': 'Kombi Ustası',
            'experience_years': 5,
            'is_verified': false,
            'verification_status': 'pending',
            'avg_rating': 0,
            'total_jobs': 0,
            'total_reviews': 0,
            'is_available': true,
            'working_districts': ['Kadikoy'],
          });
          final controller = ProfileSetupController(
            _FakeProfileRepository(
              upsertResult: const ProfileResult.failure(
                ProfileFailure.notConfigured(),
              ),
              providerUpsertResult: ProfileResult.success(providerProfile),
            ),
          );

          controller.updateProviderDraft(
            const ProviderProfileDraft(
              userId: 'user-1',
              fullName: 'Test Usta',
              phone: '5551234567',
              title: 'Usta',
              city: 'Istanbul',
              district: 'Kadikoy',
            ),
          );

          final success = await controller.submitProviderProfile();

          expect(success, isTrue);
          expect(controller.state.isCompleted, isFalse);
          expect(
            controller.state.providerVerificationStatus,
            ProviderVerificationStatus.pending,
          );

          controller.dispose();
        },
      );

      test('submit returns false when draft is null', () async {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
          ),
        );

        final success = await controller.submitCustomerProfile();
        expect(success, isFalse);

        controller.dispose();
      });
    });

    group('failure', () {
      test('clearFailure removes failure from state', () async {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
          ),
        );

        controller.updateCustomerDraft(
          const ProfileDraft(
            userId: 'user-1',
            fullName: 'Test',
            phone: '555',
            city: 'Istanbul',
            district: 'Kadikoy',
          ),
        );
        await controller.submitCustomerProfile();

        expect(controller.state.failure, isNotNull);
        controller.clearFailure();
        expect(controller.state.failure, isNull);

        controller.dispose();
      });
    });

    group('profile status', () {
      test('loadProfileSetupStatus tracks loading state', () async {
        final completer = Completer<ProfileResult<Profile?>>();
        final controller = ProfileSetupController(
          _PendingProfileRepository(profileResult: completer.future),
        );

        final future = controller.loadProfileSetupStatus(
          userId: 'user-1',
          role: UserRole.customer,
        );

        expect(controller.state.isStatusLoading, isTrue);

        completer.complete(const ProfileResult.success(null));
        await future;

        expect(controller.state.isStatusLoading, isFalse);

        controller.dispose();
      });

      test(
        'loadProfileSetupStatus marks customer completed when profile is completed',
        () async {
          final controller = ProfileSetupController(
            _FakeProfileRepository(
              upsertResult: const ProfileResult.failure(
                ProfileFailure.notConfigured(),
              ),
              currentProfile: Profile.fromJson({
                'id': 'user-1',
                'phone': '5551234567',
                'full_name': 'Test',
                'role': 'customer',
                'city': 'Istanbul',
                'district': 'Kadikoy',
                'is_active': true,
                'is_profile_completed': true,
              }),
            ),
          );

          await controller.loadProfileSetupStatus(
            userId: 'user-1',
            role: UserRole.customer,
          );

          expect(controller.state.isCompleted, isTrue);

          controller.dispose();
        },
      );

      test(
        'loadProfileSetupStatus keeps draft customer profile incomplete',
        () async {
          final controller = ProfileSetupController(
            _FakeProfileRepository(
              upsertResult: const ProfileResult.failure(
                ProfileFailure.notConfigured(),
              ),
              currentProfile: Profile.fromJson({
                'id': 'user-1',
                'phone': '5551234567',
                'full_name': 'Test',
                'role': 'customer',
                'is_active': true,
                'is_profile_completed': false,
              }),
            ),
          );

          await controller.loadProfileSetupStatus(
            userId: 'user-1',
            role: UserRole.customer,
          );

          expect(controller.state.isCompleted, isFalse);

          controller.dispose();
        },
      );

      test('loadProfileSetupStatus waits for provider profile', () async {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
            currentProfile: Profile.fromJson({
              'id': 'user-1',
              'phone': '5551234567',
              'full_name': 'Test',
              'role': 'provider',
              'city': 'Istanbul',
              'district': 'Kadikoy',
              'is_active': true,
              'is_profile_completed': true,
            }),
          ),
        );

        await controller.loadProfileSetupStatus(
          userId: 'user-1',
          role: UserRole.provider,
        );

        expect(controller.state.isCompleted, isFalse);

        controller.dispose();
      });

      test(
        'loadProfileSetupStatus keeps pending provider incomplete',
        () async {
          final controller = ProfileSetupController(
            _FakeProfileRepository(
              upsertResult: const ProfileResult.failure(
                ProfileFailure.notConfigured(),
              ),
              currentProfile: Profile.fromJson({
                'id': 'user-1',
                'phone': '5551234567',
                'full_name': 'Test',
                'role': 'provider',
                'city': 'Istanbul',
                'district': 'Kadikoy',
                'is_active': true,
                'is_profile_completed': true,
              }),
              providerProfile: ProviderProfile.fromJson({
                'id': 'provider-1',
                'profile_id': 'user-1',
                'category_id': 'category-1',
                'title': 'Kombi Ustası',
                'experience_years': 5,
                'is_verified': false,
                'verification_status': 'pending',
                'avg_rating': 0,
                'total_jobs': 0,
                'total_reviews': 0,
                'is_available': true,
                'working_districts': ['Kadikoy'],
              }),
            ),
          );

          await controller.loadProfileSetupStatus(
            userId: 'user-1',
            role: UserRole.provider,
          );

          expect(controller.state.isCompleted, isFalse);
          expect(
            controller.state.providerVerificationStatus,
            ProviderVerificationStatus.pending,
          );

          controller.dispose();
        },
      );

      test(
        'loadProfileSetupStatus uses profile role when auth role is stale',
        () async {
          final controller = ProfileSetupController(
            _FakeProfileRepository(
              upsertResult: const ProfileResult.failure(
                ProfileFailure.notConfigured(),
              ),
              currentProfile: Profile.fromJson({
                'id': 'user-1',
                'phone': '5551234567',
                'full_name': 'Test',
                'role': 'provider',
                'city': 'Istanbul',
                'district': 'Kadikoy',
                'is_active': true,
                'is_profile_completed': true,
              }),
              providerProfile: ProviderProfile.fromJson({
                'id': 'provider-1',
                'profile_id': 'user-1',
                'category_id': 'category-1',
                'title': 'Kombi Ustası',
                'experience_years': 5,
                'is_verified': false,
                'verification_status': 'pending',
                'avg_rating': 0,
                'total_jobs': 0,
                'total_reviews': 0,
                'is_available': true,
                'working_districts': ['Kadikoy'],
              }),
            ),
          );

          await controller.loadProfileSetupStatus(
            userId: 'user-1',
            role: UserRole.customer,
          );

          expect(controller.state.selectedRole, UserRole.provider);
          expect(controller.state.accountType, AccountType.provider);
          expect(controller.state.isCompleted, isFalse);
          expect(
            controller.state.providerVerificationStatus,
            ProviderVerificationStatus.pending,
          );

          controller.dispose();
        },
      );

      test(
        'loadProfileSetupStatus marks provider completed when approved',
        () async {
          final controller = ProfileSetupController(
            _FakeProfileRepository(
              upsertResult: const ProfileResult.failure(
                ProfileFailure.notConfigured(),
              ),
              currentProfile: Profile.fromJson({
                'id': 'user-1',
                'phone': '5551234567',
                'full_name': 'Test',
                'role': 'provider',
                'city': 'Istanbul',
                'district': 'Kadikoy',
                'is_active': true,
                'is_profile_completed': true,
              }),
              providerProfile: ProviderProfile.fromJson({
                'id': 'provider-1',
                'profile_id': 'user-1',
                'category_id': 'category-1',
                'title': 'Kombi Ustası',
                'experience_years': 5,
                'is_verified': true,
                'verification_status': 'approved',
                'avg_rating': 0,
                'total_jobs': 0,
                'total_reviews': 0,
                'is_available': true,
                'working_districts': ['Kadikoy'],
              }),
            ),
          );

          await controller.loadProfileSetupStatus(
            userId: 'user-1',
            role: UserRole.provider,
          );

          expect(controller.state.isCompleted, isTrue);
          expect(
            controller.state.providerVerificationStatus,
            ProviderVerificationStatus.approved,
          );

          controller.dispose();
        },
      );
    });
  });
}

class _PendingProfileRepository implements ProfileRepository {
  const _PendingProfileRepository({required this.profileResult});

  final Future<ProfileResult<Profile?>> profileResult;

  @override
  Future<ProfileResult<Profile?>> getCurrentProfile(String userId) {
    return profileResult;
  }

  @override
  Future<ProfileResult<ProfileStats>> getCustomerProfileStats(
    String userId,
  ) async {
    return const ProfileResult.success(ProfileStats());
  }

  @override
  Future<ProfileResult<CorporateProfile?>> getCorporateProfileByUserId(
    String userId,
  ) async {
    return const ProfileResult.success(null);
  }

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileByUserId(
    String userId,
  ) async {
    return const ProfileResult.success(null);
  }

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileById(
    String providerId,
  ) async {
    return const ProfileResult.success(null);
  }

  @override
  Future<ProfileResult<ProviderPaymentDetails?>>
  getProviderPaymentDetailsByUserId(String userId) async {
    return const ProfileResult.success(null);
  }

  @override
  Future<ProfileResult<List<ProviderDocument>>> getProviderDocuments(
    String providerId,
  ) async {
    return const ProfileResult.success(<ProviderDocument>[]);
  }

  @override
  Future<ProfileResult<List<String>>> getProviderPortfolioImageUrls(
    String providerId,
  ) async {
    return const ProfileResult.success(<String>[]);
  }

  @override
  Future<ProfileResult<String?>> getCategoryName(String categoryId) async {
    return const ProfileResult.success(null);
  }

  @override
  Future<ProfileResult<ProviderProfile>> updateProviderAvailability({
    required String providerProfileId,
    required bool isAvailable,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<CorporateProfile>> upsertCorporateProfile(
    CorporateProfileDraft draft,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }
}

class _FakeProfileRepository implements ProfileRepository {
  const _FakeProfileRepository({
    required this.upsertResult,
    this.currentProfile,
    this.providerProfile,
    this.providerUpsertResult,
  });

  final ProfileResult<Profile> upsertResult;
  final Profile? currentProfile;
  final ProviderProfile? providerProfile;
  final ProfileResult<ProviderProfile>? providerUpsertResult;

  @override
  Future<ProfileResult<Profile?>> getCurrentProfile(String userId) async {
    return ProfileResult.success(currentProfile);
  }

  @override
  Future<ProfileResult<ProfileStats>> getCustomerProfileStats(
    String userId,
  ) async {
    return const ProfileResult.success(ProfileStats());
  }

  @override
  Future<ProfileResult<CorporateProfile?>> getCorporateProfileByUserId(
    String userId,
  ) async {
    return const ProfileResult.success(null);
  }

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async {
    if (upsertResult.data != null) {
      return ProfileResult.success(upsertResult.data!);
    }
    return ProfileResult.failure(upsertResult.failure!);
  }

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileByUserId(
    String userId,
  ) async {
    return ProfileResult.success(providerProfile);
  }

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileById(
    String providerId,
  ) async {
    return ProfileResult.success(providerProfile);
  }

  @override
  Future<ProfileResult<ProviderPaymentDetails?>>
  getProviderPaymentDetailsByUserId(String userId) async {
    return const ProfileResult.success(null);
  }

  @override
  Future<ProfileResult<List<ProviderDocument>>> getProviderDocuments(
    String providerId,
  ) async {
    return const ProfileResult.success(<ProviderDocument>[]);
  }

  @override
  Future<ProfileResult<List<String>>> getProviderPortfolioImageUrls(
    String providerId,
  ) async {
    return const ProfileResult.success(<String>[]);
  }

  @override
  Future<ProfileResult<String?>> getCategoryName(String categoryId) async {
    return const ProfileResult.success(null);
  }

  @override
  Future<ProfileResult<ProviderProfile>> updateProviderAvailability({
    required String providerProfileId,
    required bool isAvailable,
  }) async {
    final profile = providerProfile;
    if (profile == null) {
      return const ProfileResult.failure(ProfileFailure.notConfigured());
    }
    return ProfileResult.success(profile.copyWith(isAvailable: isAvailable));
  }

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft,
  ) async {
    if (providerUpsertResult != null) return providerUpsertResult!;
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<CorporateProfile>> upsertCorporateProfile(
    CorporateProfileDraft draft,
  ) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }
}
