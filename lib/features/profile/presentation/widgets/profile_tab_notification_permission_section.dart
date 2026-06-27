import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/fcm_initializer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../notifications/presentation/controllers/notification_providers.dart';
import 'profile_tab_section.dart';

class ProfileNotificationPermissionSection extends ConsumerStatefulWidget {
  const ProfileNotificationPermissionSection({super.key});

  @override
  ConsumerState<ProfileNotificationPermissionSection> createState() =>
      _ProfileNotificationPermissionSectionState();
}

class _ProfileNotificationPermissionSectionState
    extends ConsumerState<ProfileNotificationPermissionSection> {
  NotificationSettings? _settings;
  bool _loading = true;
  bool _requesting = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await ref
        .read(fcmServiceProvider)
        .getNotificationSettings();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _loading = false;
    });
  }

  bool get _isAllowed {
    final status = _settings?.authorizationStatus;
    return status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
  }

  Future<void> _requestPermission() async {
    if (_requesting) return;
    setState(() => _requesting = true);

    try {
      final token = await ref
          .read(fcmServiceProvider)
          .requestPermissionAndGetToken();
      if (!mounted) return;

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bildirim izni verilmedi.')),
        );
        return;
      }

      final userId = ref.read(authControllerProvider).session?.user.id;
      if (userId != null) {
        await registerCurrentUserFcmToken(
          repo: ref.read(notificationRepositoryProvider),
          token: token,
          currentUserId: () =>
              ref.read(authControllerProvider).session?.user.id,
        );
      }

      await _loadSettings();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bildirimler etkinleştirildi.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Bildirimler açılamadı: $e')));
    } finally {
      if (mounted) {
        setState(() => _requesting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSection(
      icon: Icons.notifications_active_rounded,
      title: 'Bildirimler',
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: _loading
              ? const LinearProgressIndicator(minHeight: 2)
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(
                        _isAllowed
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_outlined,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _isAllowed
                            ? 'Bildirimler açık.'
                            : 'Yeni mesaj ve teklifleri anında almak için bildirimi aç.',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _isAllowed
                        ? const ProfileBadge.green('Açık')
                        : FilledButton(
                            onPressed: _requesting ? null : _requestPermission,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                            ),
                            child: _requesting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Aç'),
                          ),
                  ],
                ),
        ),
      ],
    );
  }
}
