import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/data/not_configured_profile_repository.dart';
import 'package:servio/features/profile/domain/profile_draft.dart';
import 'package:servio/features/profile/domain/profile_failure.dart';
import 'package:servio/features/profile/domain/provider_profile_draft.dart';

void main() {
  group('NotConfiguredProfileRepository', () {
    const repo = NotConfiguredProfileRepository();

    test('getCurrentProfile returns notConfigured failure', () async {
      final result = await repo.getCurrentProfile('user-1');
      expect(result.failure, isA<ProfileFailure>());
    });

    test('getCustomerProfileStats returns notConfigured failure', () async {
      final result = await repo.getCustomerProfileStats('user-1');
      expect(result.failure, isA<ProfileFailure>());
    });

    test('upsertProfile returns notConfigured failure', () async {
      final result = await repo.upsertProfile(
        const ProfileDraft(userId: 'user-1', fullName: 'Test User'),
      );
      expect(result.failure, isA<ProfileFailure>());
    });

    test('getProviderProfileByUserId returns notConfigured failure', () async {
      final result = await repo.getProviderProfileByUserId('user-1');
      expect(result.failure, isA<ProfileFailure>());
    });

    test('getProviderProfileById returns notConfigured failure', () async {
      final result = await repo.getProviderProfileById('prov-1');
      expect(result.failure, isA<ProfileFailure>());
    });

    test(
      'getProviderPaymentDetailsByUserId returns notConfigured failure',
      () async {
        final result = await repo.getProviderPaymentDetailsByUserId('user-1');
        expect(result.failure, isA<ProfileFailure>());
      },
    );

    test('getProviderDocuments returns notConfigured failure', () async {
      final result = await repo.getProviderDocuments('prov-1');
      expect(result.failure, isA<ProfileFailure>());
    });

    test('getProviderPortfolioItems returns notConfigured failure', () async {
      final result = await repo.getProviderPortfolioItems('prov-1');
      expect(result.failure, isA<ProfileFailure>());
    });

    test(
      'getProviderPortfolioCollections returns notConfigured failure',
      () async {
        final result = await repo.getProviderPortfolioCollections('prov-1');
        expect(result.failure, isA<ProfileFailure>());
      },
    );

    test('getCategoryName returns notConfigured failure', () async {
      final result = await repo.getCategoryName('cat-1');
      expect(result.failure, isA<ProfileFailure>());
    });

    test('updateProviderAvailability returns notConfigured failure', () async {
      final result = await repo.updateProviderAvailability(
        providerProfileId: 'pp-1',
        isAvailable: true,
      );
      expect(result.failure, isA<ProfileFailure>());
    });

    test('upsertProviderProfile returns notConfigured failure', () async {
      final result = await repo.upsertProviderProfile(
        const ProviderProfileDraft(
          userId: 'user-1',
          fullName: 'Test Provider',
          title: 'Tesisat Ustası',
          city: 'İstanbul',
          district: 'Kadıköy',
        ),
      );
      expect(result.failure, isA<ProfileFailure>());
    });

    test('uploadProviderDocument returns notConfigured failure', () async {
      final result = await repo.uploadProviderDocument(
        providerId: 'prov-1',
        documentTypeId: 'dt-1',
        fileUrl: 'https://example.com/doc.pdf',
      );
      expect(result.failure, isA<ProfileFailure>());
    });

    test('addPortfolioItem returns notConfigured failure', () async {
      final result = await repo.addPortfolioItem(
        providerId: 'prov-1',
        imageUrl: 'https://example.com/img.jpg',
      );
      expect(result.failure, isA<ProfileFailure>());
    });

    test('deletePortfolioItem returns notConfigured failure', () async {
      final result = await repo.deletePortfolioItem(
        providerId: 'prov-1',
        imageUrl: 'https://example.com/img.jpg',
      );
      expect(result.failure, isA<ProfileFailure>());
    });

    test('saveLegalConsents returns notConfigured failure', () async {
      final result = await repo.saveLegalConsents(
        userId: 'user-1',
        acceptedKvkk: true,
        acceptedAgreement: true,
        acceptedMarketing: false,
      );
      expect(result.failure, isA<ProfileFailure>());
    });
  });
}
