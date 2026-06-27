import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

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
    this.locatingCurrentLocation = false,
    this.locationErrorMessage,
    this.submitting = false,
    this.errorMessage,
    this.createdJob,
    this.budgetMin,
    this.budgetMax,
    this.recording = false,
    this.recordingStartTime,
    this.analyzingVoice = false,
    this.voiceTranscript,
    this.voiceWarnings = const <String>[],
    this.voiceErrorMessage,
    this.categoryNeedsConfirmation = false,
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
  final bool locatingCurrentLocation;
  final String? locationErrorMessage;
  final bool submitting;
  final String? errorMessage;
  final Job? createdJob;
  final double? budgetMin;
  final double? budgetMax;
  final bool recording;
  final DateTime? recordingStartTime;
  final bool analyzingVoice;
  final String? voiceTranscript;
  final List<String> voiceWarnings;
  final String? voiceErrorMessage;
  final bool categoryNeedsConfirmation;

  bool get canSubmit =>
      selectedCategoryId != null &&
      title.trim().isNotEmpty &&
      latitude != null &&
      longitude != null &&
      _budgetValid &&
      !categoryNeedsConfirmation &&
      !submitting &&
      !locatingCurrentLocation &&
      !recording &&
      !analyzingVoice;

  bool get _budgetValid {
    if (budgetMin != null && budgetMin! <= 0) return false;
    if (budgetMax != null && budgetMax! <= 0) return false;
    return budgetMin != null || budgetMax != null;
  }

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
    bool? locatingCurrentLocation,
    String? locationErrorMessage,
    bool? submitting,
    String? errorMessage,
    Job? createdJob,
    double? budgetMin,
    double? budgetMax,
    bool? recording,
    DateTime? recordingStartTime,
    bool? analyzingVoice,
    String? voiceTranscript,
    List<String>? voiceWarnings,
    String? voiceErrorMessage,
    bool? categoryNeedsConfirmation,
    bool clearError = false,
    bool clearLocationError = false,
    bool clearBudget = false,
    bool clearCategory = false,
    bool clearVoiceData = false,
  }) {
    return EmergencyRequestState(
      selectedCategoryId: clearCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      selectedCategoryName: clearCategory
          ? null
          : (selectedCategoryName ?? this.selectedCategoryName),
      title: title ?? this.title,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      emergencyRadiusKm: emergencyRadiusKm ?? this.emergencyRadiusKm,
      city: city ?? this.city,
      district: district ?? this.district,
      address: address ?? this.address,
      locatingCurrentLocation:
          locatingCurrentLocation ?? this.locatingCurrentLocation,
      locationErrorMessage: clearLocationError
          ? null
          : (locationErrorMessage ?? this.locationErrorMessage),
      submitting: submitting ?? this.submitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      createdJob: createdJob ?? this.createdJob,
      budgetMin: clearBudget ? null : (budgetMin ?? this.budgetMin),
      budgetMax: clearBudget ? null : (budgetMax ?? this.budgetMax),
      recording: recording ?? this.recording,
      recordingStartTime: recordingStartTime ?? this.recordingStartTime,
      analyzingVoice: analyzingVoice ?? this.analyzingVoice,
      voiceTranscript: clearVoiceData
          ? null
          : (voiceTranscript ?? this.voiceTranscript),
      voiceWarnings: clearVoiceData
          ? const <String>[]
          : (voiceWarnings ?? this.voiceWarnings),
      voiceErrorMessage: clearVoiceData
          ? null
          : (voiceErrorMessage ?? this.voiceErrorMessage),
      categoryNeedsConfirmation: clearVoiceData
          ? false
          : (categoryNeedsConfirmation ?? this.categoryNeedsConfirmation),
    );
  }
}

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
    // When AI is uncertain, drop stale values to force manual confirmation.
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
      description: _cleanVoiceDescription(description, transcript),
      budgetMin: budgetMin,
      budgetMax: budgetMax,
      clearCategory: clearCat,
      clearBudget: clearBud,
    );
  }

  String _cleanVoiceDescription(String description, String transcript) {
    final hasReporterLanguage = _hasReporterLanguage(description);
    final cleaned = description
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceFirst(
          RegExp(r'^(kullanıcı|müşteri|kişi)\s*,?\s+', caseSensitive: false),
          '',
        )
        .replaceFirst(
          RegExp(
            r'\s+(belirtiyor|ifade ediyor|söylüyor|aktarıyor)\.?$',
            caseSensitive: false,
          ),
          '.',
        )
        .trim();

    if (!hasReporterLanguage && !_hasReporterLanguage(cleaned)) {
      return cleaned;
    }

    return _cleanTranscriptFallback(transcript);
  }

  bool _hasReporterLanguage(String value) {
    return RegExp(
      r'\b(kullanıcı|müşteri|kişi|belirtiyor|ifade ediyor|söylüyor|aktarıyor)\b',
      caseSensitive: false,
    ).hasMatch(value);
  }

  String _cleanTranscriptFallback(String transcript) {
    return transcript
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAllMapped(
          RegExp(r'\b(aracım|arabam)\b', caseSensitive: false),
          (_) => 'Araç',
        )
        .replaceAllMapped(
          RegExp(r'\bistiyorum\b', caseSensitive: false),
          (_) => 'gerekiyor',
        )
        .trim();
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
