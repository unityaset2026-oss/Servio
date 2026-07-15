import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/campaign_status.dart';
import 'package:servio/l10n/generated/app_localizations_tr.dart';

void main() {
  final l10n = AppLocalizationsTr();

  group('CampaignStatus', () {
    test('has 7 statuses in correct order', () {
      expect(CampaignStatus.values.length, 7);
      expect(CampaignStatus.values, [
        CampaignStatus.draft,
        CampaignStatus.pendingReview,
        CampaignStatus.active,
        CampaignStatus.rejected,
        CampaignStatus.paused,
        CampaignStatus.expired,
        CampaignStatus.removed,
      ]);
    });

    test('value returns correct string for default names', () {
      expect(CampaignStatus.draft.value, 'draft');
      expect(CampaignStatus.active.value, 'active');
      expect(CampaignStatus.rejected.value, 'rejected');
      expect(CampaignStatus.paused.value, 'paused');
      expect(CampaignStatus.expired.value, 'expired');
      expect(CampaignStatus.removed.value, 'removed');
    });

    test('value returns snake_case for pendingReview', () {
      expect(CampaignStatus.pendingReview.value, 'pending_review');
    });

    test('label returns Turkish label for each status', () {
      expect(CampaignStatus.draft.label(l10n), l10n.draftLabel);
      expect(
        CampaignStatus.pendingReview.label(l10n),
        l10n.pendingApprovalLabel,
      );
      expect(CampaignStatus.active.label(l10n), l10n.active);
      expect(CampaignStatus.rejected.label(l10n), l10n.rejectedLabel);
      expect(CampaignStatus.paused.label(l10n), l10n.pausedLabel);
      expect(CampaignStatus.expired.label(l10n), l10n.expiredLabel);
      expect(CampaignStatus.removed.label(l10n), l10n.removedLabel);
    });

    test('all statuses have non-empty label', () {
      for (final status in CampaignStatus.values) {
        expect(status.label(l10n), isNotEmpty);
      }
    });

    test('all statuses have non-empty value', () {
      for (final status in CampaignStatus.values) {
        expect(status.value, isNotEmpty);
      }
    });
  });
}
