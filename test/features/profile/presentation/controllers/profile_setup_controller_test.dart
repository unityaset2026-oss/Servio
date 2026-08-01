import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/media/data/media_repository.dart';
import 'package:servio/features/media/domain/media_entity_type.dart';
import 'package:servio/features/media/domain/media_file.dart';
import 'package:servio/features/profile/data/profile_repository.dart';
import 'package:servio/features/profile/domain/profile.dart';
import 'package:servio/features/profile/domain/profile_draft.dart';
import 'package:servio/features/profile/domain/profile_failure.dart';
import 'package:servio/features/profile/domain/profile_result.dart';
import 'package:servio/features/profile/domain/profile_setup_step.dart';
import 'package:servio/features/profile/domain/profile_stats.dart';
import 'package:servio/features/profile/domain/provider_document.dart';
import 'package:servio/features/profile/domain/provider_payment_details.dart';
import 'package:servio/features/provider_portfolio/domain/portfolio_collection.dart';
import 'package:servio/features/provider_portfolio/domain/portfolio_item.dart';
import 'package:servio/features/profile/domain/provider_verification_status.dart';
import 'package:servio/features/profile/domain/provider_profile.dart';
import 'package:servio/features/profile/domain/provider_profile_draft.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';

class MockMediaRepository extends Mock implements MediaRepository {}

class FakeFile extends Fake implements File {}

void main() {
  late MockMediaRepository mockMediaRepo;

  setUpAll(() {
    registerFallbackValue(FakeFile());
    registerFallbackValue(MediaEntityType.providerDocument);
  });

  setUp(() {
    mockMediaRepo = MockMediaRepository();
  });

  group('ProfileSetupController', () {
    test('default state uses customer role', () {
      final controller = ProfileSetupController(
        _FakeProfileRepository(
          upsertResult: const ProfileResult.failure(
            ProfileFailure.notConfigured(),
          ),
        ),
        mockMediaRepo,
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
          mockMediaRepo,
        );

        controller.selectAccountType(AccountType.provider);
        expect(controller.state.accountType, AccountType.provider);
        expect(controller.state.selectedRole, UserRole.provider);

        controller.selectAccountType(AccountType.individual);
        expect(controller.state.accountType, AccountType.individual);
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
          mockMediaRepo,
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
          mockMediaRepo,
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
      test(
        'nextStep advances to next step and initializes profile for documents',
        () async {
          final providerProfile = ProviderProfile.fromJson({
            'id': 'provider-1',
            'profile_id': 'user-1',
            'category_id': 'cat-1',
            'title': 'T',
            'experience_years': 1,
            'is_verified': false,
            'verification_status': 'pending',
            'avg_rating': 0,
            'total_jobs': 0,
            'total_reviews': 0,
            'is_available': true,
            'working_districts': [],
          });

          final controller = ProfileSetupController(
            _FakeProfileRepository(
              upsertResult: const ProfileResult.failure(
                ProfileFailure.notConfigured(),
              ),
              providerUpsertResult: ProfileResult.success(providerProfile),
            ),
            mockMediaRepo,
          );

          controller.selectAccountType(AccountType.provider);
          expect(controller.state.currentStep, ProfileSetupStep.personalInfo);

          await controller.nextStep(); // to serviceAreas
          expect(controller.state.currentStep, ProfileSetupStep.serviceAreas);

          // Mock draft to allow initialization
          controller.updateProviderDraft(
            const ProviderProfileDraft(
              userId: 'user-1',
              fullName: 'N',
              phone: '1',
              title: 'T',
              city: 'C',
              district: 'D',
            ),
          );

          await controller.nextStep(); // to documents, triggers initialization
          expect(controller.state.currentStep, ProfileSetupStep.documents);
          expect(controller.state.providerProfileId, 'provider-1');

          await controller.nextStep(); // to paymentInfo
          expect(controller.state.currentStep, ProfileSetupStep.paymentInfo);

          await controller.nextStep(); // nowhere
          expect(controller.state.currentStep, ProfileSetupStep.paymentInfo);

          controller.dispose();
        },
      );

      test('previousStep goes back', () async {
        final providerProfile = ProviderProfile.fromJson({
          'id': 'provider-1',
          'profile_id': 'user-1',
          'category_id': 'cat-1',
          'title': 'T',
          'experience_years': 1,
          'is_verified': false,
          'verification_status': 'pending',
          'avg_rating': 0,
          'total_jobs': 0,
          'total_reviews': 0,
          'is_available': true,
          'working_districts': [],
        });

        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
            providerUpsertResult: ProfileResult.success(providerProfile),
          ),
          mockMediaRepo,
        );

        controller.selectAccountType(AccountType.provider);
        await controller.nextStep(); // to serviceAreas

        // Mock draft to allow initialization
        controller.updateProviderDraft(
          const ProviderProfileDraft(
            userId: 'user-1',
            fullName: 'N',
            phone: '1',
            title: 'T',
            city: 'C',
            district: 'D',
          ),
        );

        await controller.nextStep(); // to documents
        expect(controller.state.currentStep, ProfileSetupStep.documents);

        controller.previousStep();
        expect(controller.state.currentStep, ProfileSetupStep.serviceAreas);

        controller.previousStep();
        expect(controller.state.currentStep, ProfileSetupStep.personalInfo);

        controller.previousStep();
        expect(controller.state.currentStep, ProfileSetupStep.personalInfo);

        controller.dispose();
      });

      test('nextStep does not advance for customer', () async {
        final controller = ProfileSetupController(
          _FakeProfileRepository(
            upsertResult: const ProfileResult.failure(
              ProfileFailure.notConfigured(),
            ),
          ),
          mockMediaRepo,
        );

        await controller.nextStep();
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
          mockMediaRepo,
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
          mockMediaRepo,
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
          mockMediaRepo,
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
            mockMediaRepo,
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
          mockMediaRepo,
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
          mockMediaRepo,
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
          mockMediaRepo,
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
            mockMediaRepo,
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
            mockMediaRepo,
          );

          await controller.loadProfileSetupStatus(
            userId: 'user-1',
            role: UserRole.customer,
          );

          expect(controller.state.isCompleted, isFalse);

          controller.dispose();
        },
      );

      test(
        'loadProfileSetupStatus treats legacy customer profile as completed',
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
                'is_profile_completed': false,
              }),
            ),
            mockMediaRepo,
          );

          await controller.loadProfileSetupStatus(
            userId: 'user-1',
            role: UserRole.customer,
          );

          expect(controller.state.isCompleted, isTrue);
          expect(controller.state.selectedRole, UserRole.customer);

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
          mockMediaRepo,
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
            mockMediaRepo,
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
        'loadProfileSetupStatus uses provider profile when completion flag is stale',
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
                'is_active': true,
                'is_profile_completed': false,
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
            mockMediaRepo,
          );

          await controller.loadProfileSetupStatus(
            userId: 'user-1',
            role: UserRole.provider,
          );

          expect(controller.state.selectedRole, UserRole.provider);
          expect(controller.state.providerProfileId, 'provider-1');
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
            mockMediaRepo,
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
            mockMediaRepo,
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

    group('media management', () {
      test(
        'uploadDocument uses providerProfileId and performs rollback on failure',
        () async {
          final providerProfile = ProviderProfile.fromJson({
            'id': 'provider-actual-id',
            'profile_id': 'user-1',
            'category_id': 'cat-1',
            'title': 'T',
            'experience_years': 1,
            'is_verified': false,
            'verification_status': 'pending',
            'avg_rating': 0,
            'total_jobs': 0,
            'total_reviews': 0,
            'is_available': true,
            'working_districts': [],
          });

          final controller = ProfileSetupController(
            _FakeProfileRepository(
              upsertResult: const ProfileResult.failure(
                ProfileFailure.notConfigured(),
              ),
              currentProfile: Profile.fromJson({
                'id': 'user-1',
                'phone': '1',
                'full_name': 'N',
                'role': 'provider',
                'is_active': true,
                'is_profile_completed': true,
              }),
              providerProfile: providerProfile,
            ),
            mockMediaRepo,
          );

          // 1. Load status to get providerProfileId
          await controller.loadProfileSetupStatus(
            userId: 'user-1',
            role: UserRole.provider,
          );
          expect(controller.state.providerProfileId, 'provider-actual-id');

          // 2. Mock media upload success
          final mockFile = File('test.jpg');
          final mediaFile = MediaFile(
            id: 'm1',
            ownerId: 'u1',
            entityType: MediaEntityType.providerDocument,
            entityId: 'provider-actual-id',
            objectKey: 'key1',
            url: 'url1',
            mimeType: 'image/jpeg',
            sizeBytes: 100,
          );

          when(
            () => mockMediaRepo.uploadMedia(
              entityType: MediaEntityType.providerDocument,
              entityId: 'provider-actual-id',
              file: any(named: 'file'),
              fileName: any(named: 'fileName'),
              contentType: any(named: 'contentType'),
            ),
          ).thenAnswer((_) async => mediaFile);

          // 3. Mock repository failure to trigger rollback
          when(
            () => mockMediaRepo.deleteMedia(any()),
          ).thenAnswer((_) async => {});
          when(
            () => mockMediaRepo.deleteMediaFileRecord(any()),
          ).thenAnswer((_) async => {});

          await controller.uploadDocument(
            providerProfileId: 'provider-actual-id',
            documentTypeId: 'doc1',
            file: mockFile,
          );

          // Verify rollback was called
          verify(() => mockMediaRepo.deleteMedia('key1')).called(1);
          verify(() => mockMediaRepo.deleteMediaFileRecord('key1')).called(1);
          expect(controller.state.failure, isNotNull);

          controller.dispose();
        },
      );
    });

    test(
      'deduplicates concurrent profile status loads for same user',
      () async {
        final repository = _CountingPendingProfileRepository();
        final controller = ProfileSetupController(repository, mockMediaRepo);

        final futureA = controller.loadProfileSetupStatus(
          userId: 'user-1',
          role: UserRole.customer,
        );
        final futureB = controller.loadProfileSetupStatus(
          userId: 'user-1',
          role: UserRole.customer,
        );

        expect(repository.getCurrentProfileCallCount, 1);
        expect(controller.state.isStatusLoading, isTrue);

        repository.completeWith(
          Profile.fromJson({
            'id': 'user-1',
            'full_name': 'Test User',
            'phone': '5551112233',
            'role': 'customer',
            'customer_type': 'individual',
            'is_profile_completed': true,
          }),
        );

        await Future.wait([futureA, futureB]);

        expect(repository.getCurrentProfileCallCount, 1);
        expect(controller.state.isStatusLoading, isFalse);
        expect(controller.state.isCompleted, isTrue);

        controller.dispose();
      },
    );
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
  Future<ProfileResult<List<PortfolioItem>>> getProviderPortfolioItems(
    String providerId,
  ) async {
    return const ProfileResult.success(<PortfolioItem>[]);
  }

  @override
  Future<ProfileResult<List<PortfolioCollection>>>
  getProviderPortfolioCollections(String providerId) async {
    return const ProfileResult.success(<PortfolioCollection>[]);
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
  Future<ProfileResult<ProviderProfile>> updateProviderEmergencyService({
    required String providerProfileId,
    required bool emergencyService,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }


  @override
  Future<ProfileResult<Profile>> updatePreferredLanguage({
    required String userId,
    required String languageCode,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft, {
    bool isCompleted = true,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  @override
  Future<ProfileResult<ProviderDocument>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required String fileUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> addPortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> deletePortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> saveLegalConsents({
    required String userId,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    return const ProfileResult.success(null);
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
  Future<ProfileResult<List<PortfolioItem>>> getProviderPortfolioItems(
    String providerId,
  ) async {
    return const ProfileResult.success(<PortfolioItem>[]);
  }

  @override
  Future<ProfileResult<List<PortfolioCollection>>>
  getProviderPortfolioCollections(String providerId) async {
    return const ProfileResult.success(<PortfolioCollection>[]);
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
  Future<ProfileResult<ProviderProfile>> updateProviderEmergencyService({
    required String providerProfileId,
    required bool emergencyService,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }


  @override
  Future<ProfileResult<Profile>> updatePreferredLanguage({
    required String userId,
    required String languageCode,
  }) async {
    final profile = currentProfile;
    if (profile == null) {
      return const ProfileResult.failure(ProfileFailure.notConfigured());
    }
    return ProfileResult.success(
      profile.copyWith(preferredLanguage: languageCode),
    );
  }

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft, {
    bool isCompleted = true,
  }) async {
    if (providerUpsertResult != null) return providerUpsertResult!;
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  @override
  Future<ProfileResult<ProviderDocument>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required String fileUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> addPortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> deletePortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> saveLegalConsents({
    required String userId,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    return const ProfileResult.success(null);
  }
}

class _CountingPendingProfileRepository implements ProfileRepository {
  final Completer<ProfileResult<Profile?>> _profileCompleter =
      Completer<ProfileResult<Profile?>>();
  int getCurrentProfileCallCount = 0;

  void completeWith(Profile profile) {
    if (!_profileCompleter.isCompleted) {
      _profileCompleter.complete(ProfileResult.success(profile));
    }
  }

  @override
  Future<ProfileResult<Profile?>> getCurrentProfile(String userId) {
    getCurrentProfileCallCount += 1;
    return _profileCompleter.future;
  }

  @override
  Future<ProfileResult<ProfileStats>> getCustomerProfileStats(
    String userId,
  ) async {
    return const ProfileResult.success(ProfileStats());
  }

  @override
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
  Future<ProfileResult<List<PortfolioItem>>> getProviderPortfolioItems(
    String providerId,
  ) async {
    return const ProfileResult.success(<PortfolioItem>[]);
  }

  @override
  Future<ProfileResult<List<PortfolioCollection>>>
  getProviderPortfolioCollections(String providerId) async {
    return const ProfileResult.success(<PortfolioCollection>[]);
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
  Future<ProfileResult<ProviderProfile>> updateProviderEmergencyService({
    required String providerProfileId,
    required bool emergencyService,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }


  @override
  Future<ProfileResult<Profile>> updatePreferredLanguage({
    required String userId,
    required String languageCode,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft, {
    bool isCompleted = true,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  @override
  Future<ProfileResult<ProviderDocument>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required String fileUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> addPortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> deletePortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async {
    return const ProfileResult.failure(ProfileFailure.notConfigured());
  }

  @override
  Future<ProfileResult<void>> saveLegalConsents({
    required String userId,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    return const ProfileResult.success(null);
  }
}
