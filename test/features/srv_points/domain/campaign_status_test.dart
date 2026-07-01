import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/campaign_status.dart';

void main() {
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
      expect(CampaignStatus.draft.label, 'Taslak');
      expect(CampaignStatus.pendingReview.label, 'Onay Bekliyor');
      expect(CampaignStatus.active.label, 'Aktif');
      expect(CampaignStatus.rejected.label, 'Reddedildi');
      expect(CampaignStatus.paused.label, 'Duraklatildi');
      expect(CampaignStatus.expired.label, 'Suresi Doldu');
      expect(CampaignStatus.removed.label, 'Kaldirildi');
    });

    test('all statuses have non-empty label', () {
      for (final status in CampaignStatus.values) {
        expect(status.label, isNotEmpty);
      }
    });

    test('all statuses have non-empty value', () {
      for (final status in CampaignStatus.values) {
        expect(status.value, isNotEmpty);
      }
    });
  });
}
