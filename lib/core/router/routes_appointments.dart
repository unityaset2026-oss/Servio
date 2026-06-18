import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../../features/jobs/domain/job.dart';
import '../../features/offers/domain/offer.dart';
import '../../features/appointments/domain/appointment.dart';
import '../../features/appointments/presentation/screens/appointment_create_screen.dart';
import '../../features/appointments/presentation/screens/appointment_detail_screen.dart';
import '../../features/appointments/presentation/screens/appointments_list_screen.dart';

final List<GoRoute> appointmentRoutes = [
  GoRoute(
    path: RoutePaths.appointmentCreate,
    name: 'appointment-create',
    builder: (context, state) {
      final (Job job, Offer offer) = state.extra as (Job, Offer);
      return AppointmentCreateScreen(job: job, offer: offer);
    },
  ),
  GoRoute(
    path: RoutePaths.appointmentDetail,
    name: 'appointment-detail',
    builder: (context, state) {
      final appointment = state.extra as Appointment;
      return AppointmentDetailScreen(appointment: appointment);
    },
  ),
  GoRoute(
    path: RoutePaths.appointmentsList,
    name: 'appointments-list',
    builder: (context, state) => const AppointmentsListScreen(),
  ),
];
