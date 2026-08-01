import '../../../../l10n/generated/app_localizations.dart';
import '../../../appointments/domain/appointment_status.dart';
import '../../../payments/domain/transaction_status.dart';

String formatAppointmentStatus(AppointmentStatus status, AppLocalizations l10n) {
  return switch (status) {
    AppointmentStatus.scheduled => l10n.appointmentScheduled,
    AppointmentStatus.providerEnRoute => l10n.appointmentEnRoute,
    AppointmentStatus.inProgress => l10n.appointmentInProgress,
    AppointmentStatus.completed => l10n.appointmentCompleted,
    AppointmentStatus.cancelled => l10n.appointmentCancelled,
  };
}

String formatTransactionStatus(TransactionStatus status, AppLocalizations l10n) {
  return switch (status) {
    TransactionStatus.pending => l10n.paymentPending,
    TransactionStatus.paid => l10n.paymentPaid,
    TransactionStatus.transferred => l10n.paymentTransferred,
    TransactionStatus.refunded => l10n.paymentRefunded,
    TransactionStatus.partiallyRefunded => l10n.paymentPartiallyRefunded,
    TransactionStatus.failed => l10n.paymentFailed,
  };
}
