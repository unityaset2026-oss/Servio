import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const notificationPushEnabledKey = 'servio.notifications.push_enabled';
const notificationMessagesEnabledKey = 'servio.notifications.messages_enabled';
const notificationOffersEnabledKey = 'servio.notifications.offers_enabled';
const notificationCampaignsEnabledKey =
    'servio.notifications.campaigns_enabled';
const notificationInAppEnabledKey = 'servio.notifications.in_app_enabled';
const notificationSoundEnabledKey = 'servio.notifications.sound_enabled';
const notificationVibrationEnabledKey =
    'servio.notifications.vibration_enabled';

class NotificationSettingsState {
  const NotificationSettingsState({
    this.pushEnabled = true,
    this.messagesEnabled = true,
    this.offersEnabled = true,
    this.campaignsEnabled = true,
    this.inAppEnabled = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.isLoading = true,
    this.isSaving = false,
    this.errorMessage,
  });

  final bool pushEnabled;
  final bool messagesEnabled;
  final bool offersEnabled;
  final bool campaignsEnabled;
  final bool inAppEnabled;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;

  bool get canReceivePush =>
      pushEnabled && (messagesEnabled || offersEnabled || campaignsEnabled);

  NotificationSettingsState copyWith({
    bool? pushEnabled,
    bool? messagesEnabled,
    bool? offersEnabled,
    bool? campaignsEnabled,
    bool? inAppEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationSettingsState(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      messagesEnabled: messagesEnabled ?? this.messagesEnabled,
      offersEnabled: offersEnabled ?? this.offersEnabled,
      campaignsEnabled: campaignsEnabled ?? this.campaignsEnabled,
      inAppEnabled: inAppEnabled ?? this.inAppEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

final notificationSettingsProvider =
    StateNotifierProvider<
      NotificationSettingsController,
      NotificationSettingsState
    >((ref) {
      return NotificationSettingsController()..load();
    });

class NotificationSettingsController
    extends StateNotifier<NotificationSettingsState> {
  NotificationSettingsController() : super(const NotificationSettingsState());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      state = NotificationSettingsState(
        pushEnabled: prefs.getBool(notificationPushEnabledKey) ?? true,
        messagesEnabled: prefs.getBool(notificationMessagesEnabledKey) ?? true,
        offersEnabled: prefs.getBool(notificationOffersEnabledKey) ?? true,
        campaignsEnabled:
            prefs.getBool(notificationCampaignsEnabledKey) ?? true,
        inAppEnabled: prefs.getBool(notificationInAppEnabledKey) ?? true,
        soundEnabled: prefs.getBool(notificationSoundEnabledKey) ?? true,
        vibrationEnabled:
            prefs.getBool(notificationVibrationEnabledKey) ?? true,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Bildirim ayarları yüklenemedi.',
      );
    }
  }

  Future<void> setPushEnabled(bool value) => _save(
    notificationPushEnabledKey,
    value,
    (s) => s.copyWith(pushEnabled: value),
  );

  Future<void> setMessagesEnabled(bool value) => _save(
    notificationMessagesEnabledKey,
    value,
    (s) => s.copyWith(messagesEnabled: value),
  );

  Future<void> setOffersEnabled(bool value) => _save(
    notificationOffersEnabledKey,
    value,
    (s) => s.copyWith(offersEnabled: value),
  );

  Future<void> setCampaignsEnabled(bool value) => _save(
    notificationCampaignsEnabledKey,
    value,
    (s) => s.copyWith(campaignsEnabled: value),
  );

  Future<void> setInAppEnabled(bool value) => _save(
    notificationInAppEnabledKey,
    value,
    (s) => s.copyWith(inAppEnabled: value),
  );

  Future<void> setSoundEnabled(bool value) => _save(
    notificationSoundEnabledKey,
    value,
    (s) => s.copyWith(soundEnabled: value),
  );

  Future<void> setVibrationEnabled(bool value) => _save(
    notificationVibrationEnabledKey,
    value,
    (s) => s.copyWith(vibrationEnabled: value),
  );

  Future<void> _save(
    String key,
    bool value,
    NotificationSettingsState Function(NotificationSettingsState state) update,
  ) async {
    final previous = state;
    state = update(state).copyWith(isSaving: true, clearError: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
      state = state.copyWith(isSaving: false);
    } catch (_) {
      state = previous.copyWith(
        isSaving: false,
        errorMessage: 'Bildirim ayarı kaydedilemedi.',
      );
    }
  }
}
