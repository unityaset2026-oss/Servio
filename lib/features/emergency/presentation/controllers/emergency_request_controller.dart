import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../jobs/domain/job.dart';
import '../../data/emergency_repository.dart';
import 'emergency_providers.dart';

/// State for the emergency request form.
class EmergencyRequestState {
  const EmergencyRequestState({
    this.selectedCategoryId,
    this.selectedCategoryName,
    this.title = '',
    this.description = '',
    this.latitude,
    this.longitude,
    this.emergencyRadiusKm = 5.0,
    this.city,
    this.district,
    this.address,
    this.submitting = false,
    this.errorMessage,
    this.createdJob,
  });

  final String? selectedCategoryId;
  final String? selectedCategoryName;
  final String title;
  final String description;
  final double? latitude;
  final double? longitude;
  final double emergencyRadiusKm;
  final String? city;
  final String? district;
  final String? address;
  final bool submitting;
  final String? errorMessage;
  final Job? createdJob;

  bool get canSubmit =>
      selectedCategoryId != null &&
      title.trim().isNotEmpty &&
      latitude != null &&
      longitude != null &&
      !submitting;

  EmergencyRequestState copyWith({
    String? selectedCategoryId,
    String? selectedCategoryName,
    String? title,
    String? description,
    double? latitude,
    double? longitude,
    double? emergencyRadiusKm,
    String? city,
    String? district,
    String? address,
    bool? submitting,
    String? errorMessage,
    Job? createdJob,
    bool clearError = false,
  }) {
    return EmergencyRequestState(
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      selectedCategoryName: selectedCategoryName ?? this.selectedCategoryName,
      title: title ?? this.title,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      emergencyRadiusKm: emergencyRadiusKm ?? this.emergencyRadiusKm,
      city: city ?? this.city,
      district: district ?? this.district,
      address: address ?? this.address,
      submitting: submitting ?? this.submitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      createdJob: createdJob ?? this.createdJob,
    );
  }
}

class EmergencyRequestController
    extends StateNotifier<EmergencyRequestState> {
  EmergencyRequestController(this._repository)
      : super(const EmergencyRequestState());

  final EmergencyRepository _repository;

  void setCategory(String id, String name) {
    state = state.copyWith(
      selectedCategoryId: id,
      selectedCategoryName: name,
      clearError: true,
    );
  }

  void setTitle(String title) {
    state = state.copyWith(title: title, clearError: true);
  }

  void setDescription(String description) {
    state = state.copyWith(description: description);
  }

  void setLocation({
    required double latitude,
    required double longitude,
    String? city,
    String? district,
    String? address,
  }) {
    state = state.copyWith(
      latitude: latitude,
      longitude: longitude,
      city: city,
      district: district,
      address: address,
      clearError: true,
    );
  }

  void setRadius(double km) {
    state = state.copyWith(emergencyRadiusKm: km);
  }

  Future<void> submit() async {
    if (!state.canSubmit) return;

    state = state.copyWith(submitting: true, clearError: true);

    try {
      final data = <String, dynamic>{
        'category_id': state.selectedCategoryId,
        'title': state.title.trim(),
        'is_urgent': true,
        'latitude': state.latitude,
        'longitude': state.longitude,
        'emergency_radius_km': state.emergencyRadiusKm,
        'live_location_enabled': true,
      };

      if (state.description.isNotEmpty) {
        data['description'] = state.description.trim();
      }
      if (state.city != null) {
        data['city'] = state.city;
      }
      if (state.district != null) {
        data['district'] = state.district;
      }
      if (state.address != null) {
        data['address'] = state.address;
      }

      final job = await _repository.createEmergencyJob(data);
      state = state.copyWith(submitting: false, createdJob: job);
    } catch (e) {
      state = state.copyWith(
        submitting: false,
        errorMessage: 'Acil çağrı oluşturulamadı: $e',
      );
      rethrow;
    }
  }

  void reset() {
    state = const EmergencyRequestState();
  }
}

final emergencyRequestControllerProvider =
    StateNotifierProvider<EmergencyRequestController, EmergencyRequestState>(
  (ref) {
    final repository = ref.watch(emergencyRepositoryProvider);
    return EmergencyRequestController(repository);
  },
);
