import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../domain/conversation_summary.dart';
import '../controllers/chat_providers.dart';

class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileSetupControllerProvider);
    final currentUserId = ref.watch(authControllerProvider).session?.user.id;
    final isProvider = profileState.selectedRole == UserRole.provider;

    if (currentUserId == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Mesajlar'),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
          titleTextStyle: const TextStyle(
            color: AppColors.text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0.5,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final params = (
      role: isProvider ? 'provider' : 'customer',
      profileId: currentUserId,
    );
    final summariesAsync = ref.watch(conversationSummariesProvider(params));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mesajlar'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
      ),
      body: summariesAsync.when(
        data: (summaries) {
          if (summaries.isEmpty) {
            return const Center(child: Text('Henüz mesajlaşmanız bulunmuyor.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: summaries.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final summary = summaries[index];
              return _ConversationTile(summary: summary);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              '$e',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.summary});

  final ConversationSummary summary;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () =>
          context.push(RoutePaths.chatDetail, extra: summary.id),
      contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      leading: CircleAvatar(
        backgroundImage: summary.otherPartyAvatarUrl != null
            ? NetworkImage(summary.otherPartyAvatarUrl!)
            : null,
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        child: summary.otherPartyAvatarUrl == null
            ? const Icon(Icons.person, color: AppColors.primary)
            : null,
      ),
      title: Text(
        summary.otherPartyName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        summary.lastMessageText ?? 'Henüz mesaj yok',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (summary.lastMessageAt != null)
            Text(
              DateFormat('HH:mm').format(summary.lastMessageAt!),
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          if (summary.unreadCount > 0) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${summary.unreadCount}',
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
