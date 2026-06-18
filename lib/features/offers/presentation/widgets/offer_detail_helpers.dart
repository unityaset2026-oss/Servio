import '../../../appointments/domain/appointment_status.dart';
import '../../../payments/domain/transaction_status.dart';

String formatAppointmentStatus(AppointmentStatus status) {
  return switch (status) {
    AppointmentStatus.scheduled => 'Planlandı',
    AppointmentStatus.providerEnRoute => 'Yolda',
    AppointmentStatus.inProgress => 'Devam Ediyor',
    AppointmentStatus.completed => 'Tamamlandı',
    AppointmentStatus.cancelled => 'İptal Edildi',
  };
}

String formatTransactionStatus(TransactionStatus status) {
  return switch (status) {
    TransactionStatus.pending => 'Beklemede',
    TransactionStatus.paid => 'Ödendi',
    TransactionStatus.transferred => 'Aktarıldı',
    TransactionStatus.refunded => 'İade Edildi',
    TransactionStatus.partiallyRefunded => 'Kısmen İade Edildi',
    TransactionStatus.failed => 'Başarısız',
  };
}
