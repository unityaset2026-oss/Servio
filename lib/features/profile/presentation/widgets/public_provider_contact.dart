import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/phone_call_tile.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../chat/presentation/controllers/chat_action_controller.dart';

class PublicProviderContact extends ConsumerWidget {
  const PublicProviderContact({
    super.key,
    required this.providerId,
    required this.profileId,
    required this.phone,
  });

  final String providerId;
  final String profileId;
  final String? phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final wide = MediaQuery.of(context).size.width >= 380;
    final hPad = wide ? AppSpacing.lg : AppSpacing.md;
    final session = ref.watch(authControllerProvider).session;
    final customerId = session?.user.id;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Column(
        children: [
          PhoneCallTile(phone: phone, label: l10n.callProvider),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: customerId == null
                  ? null
                  : () async {
                      final conversationId = await ref
                          .read(chatActionControllerProvider.notifier)
                          .createDirectConversation(
                            customerId: customerId,
                            providerId: providerId,
                          );
                      if (conversationId != null && context.mounted) {
                        context.push(
                          RoutePaths.chatDetail,
                          extra: conversationId,
                        );
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.chatStartFailed),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
              icon: const Icon(Icons.chat_rounded, size: 20),
              label: Text(l10n.sendMessage),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
