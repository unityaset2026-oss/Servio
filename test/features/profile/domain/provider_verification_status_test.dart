import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/provider_verification_status.dart';

void main() {
  group('ProviderVerificationStatus', () {
    test('has 4 statuses in correct order', () {
      expect(ProviderVerificationStatus.values.length, 4);
      expect(ProviderVerificationStatus.values, [
        ProviderVerificationStatus.pending,
        ProviderVerificationStatus.approved,
        ProviderVerificationStatus.needsRevision,
        ProviderVerificationStatus.rejected,
      ]);
    });

    test('value returns JSON-compatible string', () {
      expect(ProviderVerificationStatus.pending.value, 'pending');
      expect(ProviderVerificationStatus.approved.value, 'approved');
      expect(ProviderVerificationStatus.needsRevision.value, 'needs_revision');
      expect(ProviderVerificationStatus.rejected.value, 'rejected');
    });

    test('label returns Turkish labels', () {
      expect(ProviderVerificationStatus.pending.label, 'İncelemede');
      expect(ProviderVerificationStatus.approved.label, 'Onaylandı');
      expect(ProviderVerificationStatus.needsRevision.label, 'Revizyon gerekli');
      expect(ProviderVerificationStatus.rejected.label, 'Reddedildi');
    });

    test('isApproved is true only for approved', () {
      expect(ProviderVerificationStatus.approved.isApproved, isTrue);
      expect(ProviderVerificationStatus.pending.isApproved, isFalse);
      expect(ProviderVerificationStatus.needsRevision.isApproved, isFalse);
      expect(ProviderVerificationStatus.rejected.isApproved, isFalse);
    });
  });
}
