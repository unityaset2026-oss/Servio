import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_entry.dart';
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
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
      '${CachePolicy.prefixAppointments}:customer:$customerId',
    );
  }

  Future<void> loadProviderAppointments(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) {
    return _load(
      () => _repository.getProviderAppointments(providerId, page: page),
      '${CachePolicy.prefixAppointments}:provider:$providerId',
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

  Future<Appointment?> createAppointment(Appointment appointment) async {
    final result = await _mutate(
      () => _repository.createAppointment(appointment),
      append: true,
    );
    if (result != null) {
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixAppointments);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixJobs);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixOffers);
    }
    return result;
  }

  Future<Appointment?> updateStatus(
    String appointmentId,
    AppointmentStatus status,
  ) async {
    final result = await _mutate(
      () => _repository.updateStatus(appointmentId, status),
    );
    if (result != null) {
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixAppointments);
    }
    return result;
  }

  Future<void> _load(
    Future<List<Appointment>> Function() operation,
    String cacheKey,
  ) async {
    CacheEntry<List<Appointment>>? cached;
    if (state.data == null) {
      cached = await HiveCacheStore.readList<Appointment>(
        key: cacheKey,
        fromJson: Appointment.fromJson,
        ttl: CachePolicy.ttlAppointments,
      );
      if (cached != null && !cached.isExpired(CachePolicy.ttlAppointments)) {
        state = state.copyWith(data: cached.data);
      }
    }

    if (state.data == null) {
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(clearError: true);
    }
    try {
      final appointments = await operation();
      state = state.copyWith(isLoading: false, data: appointments);
      await HiveCacheStore.writeList(
        key: cacheKey,
        toJson: (a) => a.toJson(),
        data: appointments,
      );
    } catch (error) {
      if (state.data != null) {
        state = state.copyWith(isLoading: false);
        return;
      }
      if (cached != null) {
        state = state.copyWith(isLoading: false, data: cached.data);
        return;
      }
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
