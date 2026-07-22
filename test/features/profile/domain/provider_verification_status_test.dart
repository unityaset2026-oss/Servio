import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/provider_verification_status.dart';
import 'package:servio/l10n/generated/app_localizations_tr.dart';

void main() {
  final l10n = AppLocalizationsTr();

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
      expect(ProviderVerificationStatus.pending.label(l10n), l10n.underReview);
      expect(
        ProviderVerificationStatus.approved.label(l10n),
        l10n.approvedLabel,
      );
      expect(
        ProviderVerificationStatus.needsRevision.label(l10n),
        l10n.revisionRequiredLabel,
      );
      expect(ProviderVerificationStatus.rejected.label(l10n), l10n.rejectedLabel);
    });

    test('isApproved is true only for approved', () {
      expect(ProviderVerificationStatus.approved.isApproved, isTrue);
      expect(ProviderVerificationStatus.pending.isApproved, isFalse);
      expect(ProviderVerificationStatus.needsRevision.isApproved, isFalse);
      expect(ProviderVerificationStatus.rejected.isApproved, isFalse);
    });
  });
}
