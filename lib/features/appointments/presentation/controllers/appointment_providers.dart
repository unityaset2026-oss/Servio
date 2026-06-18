import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/page_request.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../../auth/domain/user_role.dart';
import '../../../notifications/presentation/controllers/notification_providers.dart';
import '../../data/appointment_repository.dart';
import '../../domain/appointment.dart';
import '../../domain/appointment_status.dart';

final appointmentRepositoryProvider = Provider<AppointmentRepository>((ref) {
  return AppointmentRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(notificationRepositoryProvider),
  );
});

final appointmentControllerProvider =
    StateNotifierProvider<
      AppointmentController,
      AsyncControllerState<List<Appointment>>
    >((ref) {
      return AppointmentController(ref.watch(appointmentRepositoryProvider));
    });

class AppointmentController
    extends StateNotifier<AsyncControllerState<List<Appointment>>> {
  AppointmentController(this._repository) : super(const AsyncControllerState());

  final AppointmentRepository _repository;

  Future<void> loadCustomerAppointments(
    String customerId, {
    PageRequest page = const PageRequest(),
  }) {
    return _load(
      () => _repository.getCustomerAppointments(customerId, page: page),
    );
  }

  Future<void> loadProviderAppointments(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) {
    return _load(
      () => _repository.getProviderAppointments(providerId, page: page),
    );
  }

  Future<void> loadAppointmentsForRole({
    required UserRole role,
    required String userId,
    PageRequest page = const PageRequest(),
  }) {
    return role == UserRole.provider
        ? loadProviderAppointments(userId, page: page)
        : loadCustomerAppointments(userId, page: page);
  }

  Future<Appointment?> createAppointment(Appointment appointment) {
    return _mutate(
      () => _repository.createAppointment(appointment),
      append: true,
    );
  }

  Future<Appointment?> updateStatus(
    String appointmentId,
    AppointmentStatus status,
  ) {
    return _mutate(() => _repository.updateStatus(appointmentId, status));
  }

  Future<void> _load(Future<List<Appointment>> Function() operation) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final appointments = await operation();
      state = state.copyWith(isLoading: false, data: appointments);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
    }
  }

  Future<Appointment?> _mutate(
    Future<Appointment> Function() operation, {
    bool append = false,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final appointment = await operation();
      final current = state.data ?? const <Appointment>[];
      final next = append
          ? [appointment, ...current]
          : current
                .map((item) => item.id == appointment.id ? appointment : item)
                .toList();
      state = state.copyWith(isLoading: false, data: next);
      return appointment;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
      return null;
    }
  }
}
