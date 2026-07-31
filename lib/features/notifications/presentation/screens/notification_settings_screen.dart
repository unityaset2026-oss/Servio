import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/services/fcm_initializer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/notification_settings_providers.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationSettingsProvider);
    final controller = ref.read(notificationSettingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.l10n.notificationSettings),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                _StatusCard(state: state),
                const SizedBox(height: AppSpacing.md),
                _SettingsGroup(
                  title: 'Bildirim kanalları',
                  children: [
                    _SwitchRow(
                      title: 'Push bildirimleri',
                      subtitle: 'Telefonuna bildirim gönderilmesine izin ver.',
                      icon: Icons.notifications_active_outlined,
                      value: state.pushEnabled,
                      enabled: !state.isSaving,
                      onChanged: (value) async {
                        await controller.setPushEnabled(value);
                        if (value) {
                          await requestNotificationPermissionForCurrentUser(
                            ref,
                          );
                        }
                      },
                    ),
                    const Divider(height: 1),
                    _SwitchRow(
                      title: 'Uygulama içi bildirimler',
                      subtitle: 'Servio açıkken uyarıları göster.',
                      icon: Icons.inbox_outlined,
                      value: state.inAppEnabled,
                      enabled: !state.isSaving,
                      onChanged: controller.setInAppEnabled,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _SettingsGroup(
                  title: 'Bildirim türleri',
                  children: [
                    _SwitchRow(
                      title: 'Mesajlar',
                      subtitle: 'Yeni sohbet mesajları.',
                      icon: Icons.chat_bubble_outline_rounded,
                      value: state.messagesEnabled,
                      enabled: state.pushEnabled && !state.isSaving,
                      onChanged: controller.setMessagesEnabled,
                    ),
                    const Divider(height: 1),
                    _SwitchRow(
                      title: 'Teklif ve randevular',
                      subtitle: 'Teklif, randevu ve iş güncellemeleri.',
                      icon: Icons.event_available_outlined,
                      value: state.offersEnabled,
                      enabled: state.pushEnabled && !state.isSaving,
                      onChanged: controller.setOffersEnabled,
                    ),
                    const Divider(height: 1),
                    _SwitchRow(
                      title: 'Kampanyalar',
                      subtitle: 'Fırsatlar ve promosyon duyuruları.',
                      icon: Icons.campaign_outlined,
                      value: state.campaignsEnabled,
                      enabled: state.pushEnabled && !state.isSaving,
                      onChanged: controller.setCampaignsEnabled,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _SettingsGroup(
                  title: 'Uyarı tercihleri',
                  children: [
                    _SwitchRow(
                      title: 'Ses',
                      subtitle: 'Bildirim sesi çal.',
                      icon: Icons.volume_up_outlined,
                      value: state.soundEnabled,
                      enabled: state.pushEnabled && !state.isSaving,
                      onChanged: controller.setSoundEnabled,
                    ),
                    const Divider(height: 1),
                    _SwitchRow(
                      title: 'Titreşim',
                      subtitle: 'Bildirimlerde titreşim kullan.',
                      icon: Icons.vibration_rounded,
                      value: state.vibrationEnabled,
                      enabled: state.pushEnabled && !state.isSaving,
                      onChanged: controller.setVibrationEnabled,
                    ),
                  ],
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    state.errorMessage!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.state});

  final NotificationSettingsState state;

  @override
  Widget build(BuildContext context) {
    final active = state.canReceivePush && state.inAppEnabled;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: active
            ? AppColors.tertiary.withValues(alpha: 0.10)
            : AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: active
              ? AppColors.tertiary.withValues(alpha: 0.25)
              : AppColors.warning.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        children: [
          Icon(
            active ? Icons.check_circle_outline_rounded : Icons.info_outline,
            color: active ? AppColors.tertiary : AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              active
                  ? 'Bildirimler açık. Tercihlerin bu cihazda kaydediliyor.'
                  : 'Bazı bildirimler kapalı. İstediğin zaman tekrar açabilirsin.',
              style: const TextStyle(
                color: AppColors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs),
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textColor = enabled ? AppColors.text : AppColors.textMuted;
    return SwitchListTile.adaptive(
      value: value,
      onChanged: enabled ? onChanged : null,
      activeThumbColor: AppColors.secondary,
      activeTrackColor: AppColors.secondary.withValues(alpha: 0.28),
      secondary: Icon(icon, color: enabled ? AppColors.secondary : textColor),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.9)),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
    );
  }
}
