import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../domain/conversation_summary.dart';
import '../controllers/chat_providers.dart';

class ConversationsScreen extends ConsumerStatefulWidget {
  const ConversationsScreen({super.key});

  @override
  ConsumerState<ConversationsScreen> createState() =>
      _ConversationsScreenState();
}

class _ConversationsScreenState extends ConsumerState<ConversationsScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesSearch(ConversationSummary summary) {
    if (_searchQuery.isEmpty) return true;
    final q = _searchQuery.toLowerCase();
    return [
      summary.otherPartyName,
      summary.lastMessageText,
      summary.jobTitle,
      summary.jobCity,
      summary.jobDistrict,
    ].any((v) => v?.toLowerCase().contains(q) ?? false);
  }

  Future<void> _deleteConversation(
    ConversationSummary summary,
    ({String role, String profileId}) params,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.deleteConversation),
        content: Text(context.l10n.removeConversation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ref
          .read(chatRepositoryProvider)
          .deleteConversationForMe(conversationId: summary.id);
      ref.invalidate(conversationSummariesProvider(params));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.deleteConversationFailed(error.toString())),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileSetupControllerProvider);
    final currentUserId = ref.watch(authControllerProvider).session?.user.id;
    final isProvider = profileState.selectedRole == UserRole.provider;

    if (currentUserId == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: _buildAppBar(),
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
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSearchField(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(conversationSummariesProvider(params));
              },
              child: summariesAsync.when(
                data: (summaries) {
                  final filtered = summaries.where(_matchesSearch).toList();
                  if (filtered.isEmpty) {
                    return summaries.isEmpty
                        ? _ConversationEmptyState(isProvider: isProvider)
                        : const _NoSearchResults();
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      AppSpacing.lg,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final summary = filtered[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _ConversationTile(
                          summary: summary,
                          isProvider: isProvider,
                          onDelete: () => _deleteConversation(summary, params),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => _ConversationErrorState(
                  message: '$e',
                  onRetry: () =>
                      ref.invalidate(conversationSummariesProvider(params)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(context.l10n.messages),
      centerTitle: true,
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      titleTextStyle: const TextStyle(
        color: AppColors.text,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: 1.2,
      ),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => setState(() => _searchQuery = v),
        style: const TextStyle(fontSize: 14, color: AppColors.text),
        decoration: InputDecoration(
          hintText: context.l10n.searchMessageOrPerson,
          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textMuted,
            size: 18,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 16),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: AppColors.surface,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            borderSide: BorderSide(
              color: AppColors.border.withValues(alpha: 0.8),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class _NoSearchResults extends StatelessWidget {
  const _NoSearchResults();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.noResultsFound,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationEmptyState extends StatelessWidget {
  const _ConversationEmptyState({required this.isProvider});

  final bool isProvider;

  @override
  Widget build(BuildContext context) {
    final subtitle = isProvider
        ? context.l10n.conversationEmptyProvider
        : context.l10n.conversationEmptyCustomer;

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.noConversationsYet,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationErrorState extends StatelessWidget {
  const _ConversationErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.18),
                ),
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 14,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(context.l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.summary,
    required this.isProvider,
    required this.onDelete,
  });

  final ConversationSummary summary;
  final bool isProvider;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final hasUnread = summary.unreadCount > 0;

    return Dismissible(
      key: ValueKey(summary.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: Material(
        color: hasUnread
            ? AppColors.primary.withValues(alpha: 0.02)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: () => context.push(RoutePaths.chatDetail, extra: summary),
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border(
                left: hasUnread
                    ? const BorderSide(color: AppColors.secondary, width: 3)
                    : BorderSide.none,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withValues(alpha: 0.06),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    if (!isProvider && summary.providerId.isNotEmpty) {
                      context.push(
                        RoutePaths.providerPublicProfile,
                        extra: summary.providerId,
                      );
                    }
                  },
                  child: _ConversationAvatar(summary: summary),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              summary.otherPartyName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.text,
                                fontSize: 14,
                                fontWeight: hasUnread
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                          if (summary.lastMessageAt != null) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              _formatConversationTime(summary.lastMessageAt!, context),
                              style: TextStyle(
                                fontSize: 10,
                                color: hasUnread
                                    ? AppColors.secondary
                                    : AppColors.textMuted,
                                fontWeight: hasUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (summary.jobTitle != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        _JobChip(
                          jobTitle: summary.jobTitle!,
                          jobStatus: summary.jobStatus,
                          jobCity: summary.jobCity,
                          jobDistrict: summary.jobDistrict,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xxs),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                               summary.lastMessageText ?? context.l10n.noMessagesYet,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: hasUnread
                                    ? AppColors.textSecondary
                                    : AppColors.textMuted,
                                fontSize: 12,
                                height: 1.3,
                                fontWeight: hasUnread
                                    ? FontWeight.w500
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (hasUnread) ...[
                            const SizedBox(width: AppSpacing.xs),
                            _UnreadBadge(count: summary.unreadCount),
                          ],
                        ],
                      ),
                      if (summary.latestOfferStatus != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        _MiniStatusRow(summary: summary),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatConversationTime(DateTime value, BuildContext context) {
    final now = DateTime.now();
    final isToday =
        value.year == now.year &&
        value.month == now.month &&
        value.day == now.day;
    if (isToday) return DateFormat('HH:mm').format(value);
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday =
        value.year == yesterday.year &&
        value.month == yesterday.month &&
        value.day == yesterday.day;
    if (isYesterday) return context.l10n.yesterday;
    return DateFormat('dd.MM').format(value);
  }
}

class _ConversationAvatar extends StatelessWidget {
  const _ConversationAvatar({required this.summary});

  final ConversationSummary summary;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 22,
      backgroundImage: summary.otherPartyAvatarUrl != null
          ? NetworkImage(summary.otherPartyAvatarUrl!)
          : null,
      backgroundColor: AppColors.primary.withValues(alpha: 0.07),
      child: summary.otherPartyAvatarUrl == null
          ? Text(
              _initials(summary.otherPartyName),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            )
          : null,
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }
}

class _JobChip extends StatelessWidget {
  const _JobChip({
    required this.jobTitle,
    this.jobStatus,
    this.jobCity,
    this.jobDistrict,
  });

  final String jobTitle;
  final String? jobStatus;
  final String? jobCity;
  final String? jobDistrict;

  @override
  Widget build(BuildContext context) {
    final locationParts = [jobCity, jobDistrict].whereType<String>();
    final locationText = locationParts.isNotEmpty
        ? locationParts.join(', ')
        : null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.build_rounded,
                size: 11,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  jobTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (locationText != null) ...[
          const SizedBox(width: AppSpacing.xxs),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 10,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 2),
                Text(
                  locationText,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MiniStatusRow extends StatelessWidget {
  const _MiniStatusRow({required this.summary});

  final ConversationSummary summary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (summary.latestOfferStatus != null) ...[
          _MiniStatusChip(label: _offerStatusLabel(summary.latestOfferStatus!, context)),
          const SizedBox(width: AppSpacing.xxs),
        ],
      ],
    );
  }

  String _offerStatusLabel(String status, BuildContext context) {
    switch (status) {
      case 'pending':
        return context.l10n.offerStatusPendingLabel;
      case 'accepted':
        return context.l10n.offerStatusAcceptedLabel;
      case 'rejected':
        return context.l10n.offerStatusRejectedLabel;
      case 'cancelled':
        return context.l10n.cancelled;
      default:
        return status;
    }
  }
}

class _MiniStatusChip extends StatelessWidget {
  const _MiniStatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.tertiary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.tertiary,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
