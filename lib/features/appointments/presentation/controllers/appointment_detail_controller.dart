import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/errors/repository_exception.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/appointment_repository.dart';
import '../../domain/appointment.dart';
import '../../domain/appointment_status.dart';
import '../controllers/appointment_providers.dart';

class AppointmentDetailState {
  final bool isUpdating;
  final RepositoryException? failure;

  AppointmentDetailState({this.isUpdating = false, this.failure});

  AppointmentDetailState copyWith({
    bool? isUpdating,
    RepositoryException? failure,
    bool clearFailure = false,
  }) {
    return AppointmentDetailState(
      isUpdating: isUpdating ?? this.isUpdating,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}

class AppointmentDetailController
    extends StateNotifier<AppointmentDetailState> {
  AppointmentDetailController(this._repository)
    : super(AppointmentDetailState());

  final AppointmentRepository _repository;

  Future<Appointment?> updateStatus(
    String appointmentId,
    AppointmentStatus status,
  ) async {
    state = state.copyWith(isUpdating: true, clearFailure: true);
    try {
      final updated = await _repository.updateStatus(appointmentId, status);
      state = state.copyWith(isUpdating: false);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixAppointments);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixJobs);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixOffers);
      return updated;
    } catch (e) {
      state = state.copyWith(
        isUpdating: false,
        failure: repositoryExceptionFromObject(e),
      );
      return null;
    }
  }
}

final appointmentDetailControllerProvider =
    StateNotifierProvider.autoDispose<
      AppointmentDetailController,
      AppointmentDetailState
    >((ref) {
      return AppointmentDetailController(
        ref.watch(appointmentRepositoryProvider),
      );
    });
