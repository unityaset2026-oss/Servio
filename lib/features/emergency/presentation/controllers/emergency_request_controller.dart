import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

import '../../data/emergency_repository.dart';
import 'emergency_providers.dart';
import 'emergency_request_state.dart';
import 'emergency_voice_analysis_mapper.dart';

export 'emergency_request_state.dart';
export 'emergency_voice_analysis_mapper.dart';

class EmergencyRequestController extends StateNotifier<EmergencyRequestState> {
  EmergencyRequestController(this._repository)
    : super(const EmergencyRequestState());

  static const _maxRecordingSeconds = 30;

  final EmergencyRepository _repository;
  AudioRecorder? _audioRecorder;
  Timer? _recordingTimer;

  AudioRecorder get _recorder => _audioRecorder ??= AudioRecorder();

  void setCategory(String id, String name) {
    state = state.copyWith(
      selectedCategoryId: id,
      selectedCategoryName: name,
      categoryNeedsConfirmation: false,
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
      locatingCurrentLocation: false,
      clearLocationError: true,
      clearError: true,
    );
  }

  void setCurrentLocationLookupInProgress() {
    state = state.copyWith(
      locatingCurrentLocation: true,
      clearLocationError: true,
    );
  }

  void setCurrentLocationError(String message) {
    state = state.copyWith(
      locatingCurrentLocation: false,
      locationErrorMessage: message,
    );
  }

  void setRadius(double km) {
    state = state.copyWith(emergencyRadiusKm: km);
  }

  void setBudget({double? min, double? max}) {
    final clearing = min == null && max == null;
    state = state.copyWith(
      budgetMin: min,
      budgetMax: max,
      clearBudget: clearing,
      clearError: true,
    );
  }

  void startVoiceRecording() {
    state = state.copyWith(
      recording: true,
      recordingStartTime: DateTime.now(),
      clearVoiceData: true,
    );
  }

  Future<void> stopAndAnalyzeVoice() async {
    if (!state.recording || state.analyzingVoice) return;

    _recordingTimer?.cancel();
    _recordingTimer = null;
    state = state.copyWith(analyzingVoice: true, recording: false);

    final String? path;
    try {
      path = await _recorder.stop();
    } on Exception catch (e) {
      setVoiceError('Ses kaydı durdurulamadı: $e');
      return;
    }

    if (path == null) {
      setVoiceError('Ses kaydı alınamadı. Lütfen tekrar deneyin.');
      return;
    }

    try {
      final analysis = await _repository.analyzeVoiceRequest(
        audioFile: File(path),
        city: state.city,
        district: state.district,
      );

      applyVoiceAnalysis(
        transcript: analysis.transcript,
        title: analysis.title,
        description: analysis.description,
        categoryId: analysis.categoryId,
        categoryName: analysis.categoryName,
        categoryConfidence: analysis.categoryConfidence,
        budgetMin: analysis.budgetMin,
        budgetMax: analysis.budgetMax,
        budgetConfidence: analysis.budgetConfidence,
        needsBudget: analysis.needsBudget,
        needsCategoryConfirmation: analysis.needsCategoryConfirmation,
        warnings: analysis.warnings,
      );
    } on Exception catch (e) {
      setVoiceError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> cancelVoiceRecording() async {
    await _recorder.cancel();
    _recordingTimer?.cancel();
    _recordingTimer = null;
    state = state.copyWith(
      recording: false,
      recordingStartTime: null,
      clearVoiceData: true,
    );
  }

  Future<bool> requestMicrophonePermission() async {
    return _recorder.hasPermission();
  }

  Future<void> beginRecording() async {
    final hasPermission = await requestMicrophonePermission();
    if (!hasPermission) {
      setVoiceError('Mikrofon izni olmadan sesli talep oluşturulamaz.');
      return;
    }

    try {
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 22050,
          bitRate: 32000,
        ),
        path:
            '${Directory.systemTemp.path}/emergency_voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );
      startVoiceRecording();
      _recordingTimer?.cancel();
      _recordingTimer = Timer(
        const Duration(seconds: _maxRecordingSeconds),
        stopAndAnalyzeVoice,
      );
    } on Exception catch (e) {
      setVoiceError('Ses kaydı başlatılamadı: $e');
    }
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _audioRecorder?.dispose();
    super.dispose();
  }

  void applyVoiceAnalysis({
    required String transcript,
    required String title,
    required String description,
    String? categoryId,
    String? categoryName,
    double? categoryConfidence,
    double? budgetMin,
    double? budgetMax,
    double? budgetConfidence,
    bool needsBudget = false,
    bool needsCategoryConfirmation = false,
    List<String> warnings = const <String>[],
  }) {
    final clearCat = needsCategoryConfirmation && categoryId == null;
    final clearBud = needsBudget && budgetMin == null && budgetMax == null;

    state = state.copyWith(
      analyzingVoice: false,
      voiceTranscript: transcript,
      voiceWarnings: warnings,
      voiceErrorMessage: null,
      categoryNeedsConfirmation: needsCategoryConfirmation,
      selectedCategoryId: categoryId,
      selectedCategoryName: categoryName,
      title: title,
      description: VoiceDescriptionCleaner.clean(description, transcript),
      budgetMin: budgetMin,
      budgetMax: budgetMax,
      clearCategory: clearCat,
      clearBudget: clearBud,
    );
  }

  void setVoiceError(String message) {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    state = state.copyWith(
      recording: false,
      analyzingVoice: false,
      voiceErrorMessage: message,
    );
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
      if (state.budgetMin != null) {
        data['budget_min'] = state.budgetMin;
      }
      if (state.budgetMax != null) {
        data['budget_max'] = state.budgetMax;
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
    StateNotifierProvider<EmergencyRequestController, EmergencyRequestState>((
      ref,
    ) {
      final repository = ref.watch(emergencyRepositoryProvider);
      return EmergencyRequestController(repository);
    });
