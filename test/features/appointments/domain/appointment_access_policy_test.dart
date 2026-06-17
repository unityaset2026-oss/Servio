import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/appointments/domain/appointment_access_policy.dart';
import 'package:servio/features/appointments/domain/appointment_status.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/offers/domain/offer_status.dart';

void main() {
  final acceptedOffer = Offer(
    id: 'offer-1',
    jobId: 'job-1',
    providerId: 'prov-1',
    price: 500.0,
    status: OfferStatus.accepted,
  );

  final pendingOffer = Offer(
    id: 'offer-2',
    jobId: 'job-2',
    providerId: 'prov-2',
    price: 300.0,
    status: OfferStatus.pending,
  );

  group('AppointmentAccessPolicy.canScheduleAppointment', () {
    test('returns true for accepted offer', () {
      expect(
        AppointmentAccessPolicy.canScheduleAppointment(acceptedOffer),
        isTrue,
      );
    });

    test('returns false for null offer', () {
      expect(AppointmentAccessPolicy.canScheduleAppointment(null), isFalse);
    });

    test('returns false for pending offer', () {
      expect(
        AppointmentAccessPolicy.canScheduleAppointment(pendingOffer),
        isFalse,
      );
    });

    test('returns false for rejected offer', () {
      final rejected = Offer(
        id: 'offer-3',
        jobId: 'job-3',
        providerId: 'prov-3',
        price: 300.0,
        status: OfferStatus.rejected,
      );
      expect(
        AppointmentAccessPolicy.canScheduleAppointment(rejected),
        isFalse,
      );
    });

    test('returns false for cancelled offer', () {
      final cancelled = Offer(
        id: 'offer-4',
        jobId: 'job-4',
        providerId: 'prov-4',
        price: 300.0,
        status: OfferStatus.cancelled,
      );
      expect(
        AppointmentAccessPolicy.canScheduleAppointment(cancelled),
        isFalse,
      );
    });
  });

  group('AppointmentAccessPolicy.canStartAppointment', () {
    test('returns true for provider with scheduled status', () {
      expect(
        AppointmentAccessPolicy.canStartAppointment(
          AppointmentStatus.scheduled,
          UserRole.provider,
        ),
        isTrue,
      );
    });

    test('returns false for customer with scheduled status', () {
      expect(
        AppointmentAccessPolicy.canStartAppointment(
          AppointmentStatus.scheduled,
          UserRole.customer,
        ),
        isFalse,
      );
    });

    test('returns false for provider with inProgress status', () {
      expect(
        AppointmentAccessPolicy.canStartAppointment(
          AppointmentStatus.inProgress,
          UserRole.provider,
        ),
        isFalse,
      );
    });

    test('returns false for completed status', () {
      expect(
        AppointmentAccessPolicy.canStartAppointment(
          AppointmentStatus.completed,
          UserRole.provider,
        ),
        isFalse,
      );
    });
  });

  group('AppointmentAccessPolicy.canCompleteAppointment', () {
    test('returns true for provider with inProgress status', () {
      expect(
        AppointmentAccessPolicy.canCompleteAppointment(
          AppointmentStatus.inProgress,
          UserRole.provider,
        ),
        isTrue,
      );
    });

    test('returns false for customer with inProgress status', () {
      expect(
        AppointmentAccessPolicy.canCompleteAppointment(
          AppointmentStatus.inProgress,
          UserRole.customer,
        ),
        isFalse,
      );
    });

    test('returns false for provider with scheduled status', () {
      expect(
        AppointmentAccessPolicy.canCompleteAppointment(
          AppointmentStatus.scheduled,
          UserRole.provider,
        ),
        isFalse,
      );
    });
  });

  group('AppointmentAccessPolicy.canCancelAppointment', () {
    test('returns true for scheduled status', () {
      expect(
        AppointmentAccessPolicy.canCancelAppointment(
          AppointmentStatus.scheduled,
          UserRole.customer,
        ),
        isTrue,
      );
      expect(
        AppointmentAccessPolicy.canCancelAppointment(
          AppointmentStatus.scheduled,
          UserRole.provider,
        ),
        isTrue,
      );
    });

    test('returns true for inProgress status (matching backend RPC)', () {
      expect(
        AppointmentAccessPolicy.canCancelAppointment(
          AppointmentStatus.inProgress,
          UserRole.provider,
        ),
        isTrue,
      );
      expect(
        AppointmentAccessPolicy.canCancelAppointment(
          AppointmentStatus.inProgress,
          UserRole.customer,
        ),
        isTrue,
      );
    });

    test('returns false for completed status', () {
      expect(
        AppointmentAccessPolicy.canCancelAppointment(
          AppointmentStatus.completed,
          UserRole.provider,
        ),
        isFalse,
      );
    });

    test('returns false for cancelled status', () {
      expect(
        AppointmentAccessPolicy.canCancelAppointment(
          AppointmentStatus.cancelled,
          UserRole.provider,
        ),
        isFalse,
      );
    });
  });

  group('AppointmentAccessPolicy.isTerminal', () {
    test('returns true for completed', () {
      expect(
        AppointmentAccessPolicy.isTerminal(AppointmentStatus.completed),
        isTrue,
      );
    });

    test('returns true for cancelled', () {
      expect(
        AppointmentAccessPolicy.isTerminal(AppointmentStatus.cancelled),
        isTrue,
      );
    });

    test('returns false for scheduled', () {
      expect(
        AppointmentAccessPolicy.isTerminal(AppointmentStatus.scheduled),
        isFalse,
      );
    });

    test('returns false for inProgress', () {
      expect(
        AppointmentAccessPolicy.isTerminal(AppointmentStatus.inProgress),
        isFalse,
      );
    });
  });
}
