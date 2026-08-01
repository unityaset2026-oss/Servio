import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/appointments/domain/appointment_status.dart';
import 'package:servio/features/offers/presentation/widgets/offer_detail_helpers.dart';
import 'package:servio/features/payments/domain/transaction_status.dart';
import 'package:servio/l10n/generated/app_localizations_tr.dart';

void main() {
  final l10n = AppLocalizationsTr();

  group('formatAppointmentStatus', () {
    test('returns correct label for each status', () {
      expect(formatAppointmentStatus(AppointmentStatus.scheduled, l10n),
          'Planlandı');
      expect(formatAppointmentStatus(AppointmentStatus.providerEnRoute, l10n),
          'Yolda');
      expect(formatAppointmentStatus(AppointmentStatus.inProgress, l10n),
          'Devam Ediyor');
      expect(formatAppointmentStatus(AppointmentStatus.completed, l10n),
          'Tamamlandı');
      expect(formatAppointmentStatus(AppointmentStatus.cancelled, l10n),
          'İptal Edildi');
    });

    test('returns non-empty string for all statuses', () {
      for (final status in AppointmentStatus.values) {
        expect(formatAppointmentStatus(status, l10n), isNotEmpty);
      }
    });
  });

  group('formatTransactionStatus', () {
    test('returns correct label for each status', () {
      expect(formatTransactionStatus(TransactionStatus.pending, l10n),
          'Beklemede');
      expect(formatTransactionStatus(TransactionStatus.paid, l10n), 'Ödendi');
      expect(formatTransactionStatus(TransactionStatus.transferred, l10n),
          'Aktarıldı');
      expect(formatTransactionStatus(TransactionStatus.refunded, l10n),
          'İade Edildi');
      expect(formatTransactionStatus(TransactionStatus.partiallyRefunded, l10n),
          'Kısmen İade Edildi');
      expect(formatTransactionStatus(TransactionStatus.failed, l10n),
          'Başarısız');
    });

    test('returns non-empty string for all statuses', () {
      for (final status in TransactionStatus.values) {
        expect(formatTransactionStatus(status, l10n), isNotEmpty);
      }
    });
  });
}
