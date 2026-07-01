import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/appointments/domain/appointment_status.dart';
import 'package:servio/features/offers/presentation/widgets/offer_detail_helpers.dart';
import 'package:servio/features/payments/domain/transaction_status.dart';

void main() {
  group('formatAppointmentStatus', () {
    test('returns correct Turkish label for each status', () {
      expect(formatAppointmentStatus(AppointmentStatus.scheduled), 'Planlandı');
      expect(
        formatAppointmentStatus(AppointmentStatus.providerEnRoute),
        'Yolda',
      );
      expect(
        formatAppointmentStatus(AppointmentStatus.inProgress),
        'Devam Ediyor',
      );
      expect(
        formatAppointmentStatus(AppointmentStatus.completed),
        'Tamamlandı',
      );
      expect(
        formatAppointmentStatus(AppointmentStatus.cancelled),
        'İptal Edildi',
      );
    });

    test('returns non-empty string for all statuses', () {
      for (final status in AppointmentStatus.values) {
        expect(formatAppointmentStatus(status), isNotEmpty);
      }
    });
  });

  group('formatTransactionStatus', () {
    test('returns correct Turkish label for each status', () {
      expect(formatTransactionStatus(TransactionStatus.pending), 'Beklemede');
      expect(formatTransactionStatus(TransactionStatus.paid), 'Ödendi');
      expect(
        formatTransactionStatus(TransactionStatus.transferred),
        'Aktarıldı',
      );
      expect(
        formatTransactionStatus(TransactionStatus.refunded),
        'İade Edildi',
      );
      expect(
        formatTransactionStatus(TransactionStatus.partiallyRefunded),
        'Kısmen İade Edildi',
      );
      expect(formatTransactionStatus(TransactionStatus.failed), 'Başarısız');
    });

    test('returns non-empty string for all statuses', () {
      for (final status in TransactionStatus.values) {
        expect(formatTransactionStatus(status), isNotEmpty);
      }
    });
  });
}
