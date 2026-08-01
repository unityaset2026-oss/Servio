import '../../auth/domain/user_role.dart';
import '../../offers/domain/offer.dart';
import '../../offers/domain/offer_status.dart';
import 'appointment_status.dart';

class AppointmentAccessPolicy {
  // Faz 4: accepted offer yeterli, odeme kontrolu yok
  static bool canScheduleAppointment(Offer? acceptedOffer) {
    if (acceptedOffer == null) return false;
    return acceptedOffer.status == OfferStatus.accepted;
  }

  // Provider aksiyonlari gorunurlugu

  /// Provider can mark as en route when appointment is [scheduled].
  static bool canMarkEnRoute(AppointmentStatus status, UserRole role) {
    return role == UserRole.provider && status == AppointmentStatus.scheduled;
  }

  /// Provider can start the appointment when it's [scheduled] or [providerEnRoute].
  static bool canStartAppointment(AppointmentStatus status, UserRole role) {
    return role == UserRole.provider &&
        (status == AppointmentStatus.scheduled ||
            status == AppointmentStatus.providerEnRoute);
  }

  static bool canCompleteAppointment(AppointmentStatus status, UserRole role) {
    return role == UserRole.provider && status == AppointmentStatus.inProgress;
  }

  // Backend allows scheduled/provider_en_route/in_progress -> cancelled
  static bool canCancelAppointment(AppointmentStatus status, UserRole role) {
    return status == AppointmentStatus.scheduled ||
        status == AppointmentStatus.providerEnRoute ||
        status == AppointmentStatus.inProgress;
  }

  // Terminal durumlarda hic aksiyon gosterilmez
  static bool isTerminal(AppointmentStatus status) {
    return status == AppointmentStatus.completed ||
        status == AppointmentStatus.cancelled;
  }
}
