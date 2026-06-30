import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/errors/repository_exception.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/appointment_repository.dart';
import '../../domain/appointment.dart';
import '../controllers/appointment_providers.dart';

class AppointmentCreateState {
  final bool isSubmitting;
  final RepositoryException? failure;

  AppointmentCreateState({this.isSubmitting = false, this.failure});

  AppointmentCreateState copyWith({
    bool? isSubmitting,
    RepositoryException? failure,
    bool clearFailure = false,
  }) {
    return AppointmentCreateState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}

class AppointmentCreateController
    extends StateNotifier<AppointmentCreateState> {
  AppointmentCreateController(this._repository)
    : super(AppointmentCreateState());

  final AppointmentRepository _repository;

  Future<Appointment?> createAppointmentForOffer({
    required String offerId,
    required DateTime scheduledAt,
    String? address,
    String? note,
  }) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    try {
      final appointment = await _repository.createAppointmentForOffer(
        offerId: offerId,
        scheduledAt: scheduledAt,
        address: address,
        note: note,
      );
      state = state.copyWith(isSubmitting: false);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixAppointments);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixJobs);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixOffers);
      return appointment;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        failure: repositoryExceptionFromObject(e),
      );
      return null;
    }
  }

  void clearFailure() {
    state = state.copyWith(clearFailure: true);
  }
}

final appointmentCreateControllerProvider =
    StateNotifierProvider.autoDispose<
      AppointmentCreateController,
      AppointmentCreateState
    >((ref) {
      return AppointmentCreateController(
        ref.watch(appointmentRepositoryProvider),
      );
    });
