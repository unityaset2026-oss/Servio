import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/notifications/presentation/controllers/notification_settings_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('load uses enabled defaults when no preferences exist', () async {
    final controller = NotificationSettingsController();

    await controller.load();

    expect(controller.state.isLoading, isFalse);
    expect(controller.state.pushEnabled, isTrue);
    expect(controller.state.messagesEnabled, isTrue);
    expect(controller.state.offersEnabled, isTrue);
    expect(controller.state.campaignsEnabled, isTrue);
    expect(controller.state.inAppEnabled, isTrue);
    expect(controller.state.soundEnabled, isTrue);
    expect(controller.state.vibrationEnabled, isTrue);
    expect(controller.state.canReceivePush, isTrue);
  });

  test('setMessagesEnabled persists preference', () async {
    final controller = NotificationSettingsController();
    await controller.load();

    await controller.setMessagesEnabled(false);

    final prefs = await SharedPreferences.getInstance();
    expect(controller.state.messagesEnabled, isFalse);
    expect(prefs.getBool(notificationMessagesEnabledKey), isFalse);
  });
}
