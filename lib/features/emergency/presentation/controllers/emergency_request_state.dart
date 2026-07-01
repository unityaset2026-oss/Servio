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
  final dynamic createdJob;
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
    dynamic createdJob,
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
