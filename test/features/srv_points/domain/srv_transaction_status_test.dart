import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/srv_transaction_status.dart';
import 'package:servio/l10n/generated/app_localizations_tr.dart';

void main() {
  final l10n = AppLocalizationsTr();

  group('SrvTransactionStatus', () {
    test('has 5 statuses', () {
      expect(SrvTransactionStatus.values.length, 5);
    });

    test('value returns correct string', () {
      expect(SrvTransactionStatus.approved.value, 'approved');
      expect(SrvTransactionStatus.pending.value, 'pending');
      expect(SrvTransactionStatus.underReview.value, 'under_review');
      expect(SrvTransactionStatus.cancelled.value, 'cancelled');
      expect(SrvTransactionStatus.refunded.value, 'refunded');
    });

    test('label returns Turkish label for each status', () {
      expect(SrvTransactionStatus.approved.label(l10n), l10n.txnApproved);
      expect(SrvTransactionStatus.pending.label(l10n), l10n.txnPending);
      expect(
        SrvTransactionStatus.underReview.label(l10n),
        l10n.txnUnderReview,
      );
      expect(SrvTransactionStatus.cancelled.label(l10n), l10n.txnCancelled);
      expect(SrvTransactionStatus.refunded.label(l10n), l10n.txnRefunded);
    });

    test('all statuses have non-empty value and label', () {
      for (final status in SrvTransactionStatus.values) {
        expect(status.value, isNotEmpty);
        expect(status.label(l10n), isNotEmpty);
      }
    });
  });
}
