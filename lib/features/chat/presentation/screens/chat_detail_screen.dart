import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../../../core/constants/route_paths.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/domain/location_result.dart';
import '../../../../shared/domain/location_view_extra.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../jobs/presentation/controllers/job_providers.dart';
import '../../../media/data/media_repository.dart';
import '../../../media/domain/media_entity_type.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../domain/conversation_summary.dart';
import '../../domain/message.dart';
import '../controllers/chat_action_controller.dart';
import '../controllers/chat_providers.dart';
import '../widgets/message_bubble.dart';

class ChatDetailScreen extends ConsumerStatefulWidget {
  const ChatDetailScreen({
    super.key,
    required this.conversationId,
    this.summary,
  });

  final String conversationId;
  final ConversationSummary? summary;

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final _messageCtrl = TextEditingController();
  final _scrollController = ScrollController();
  bool _isUploading = false;
  bool _isSending = false;
  ConversationSummary? _summary;
  bool _didInitialScroll = false;

  @override
  void initState() {
    super.initState();
    _summary = widget.summary;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(chatRepositoryProvider)
          .markConversationRead(widget.conversationId);
      _tryLoadSummaryIfMissing();
    });
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _tryLoadSummaryIfMissing() {
    if (_summary != null) return;
    final profileState = ref.read(profileSetupControllerProvider);
    final currentUserId = ref.read(authControllerProvider).session?.user.id;
    final isProvider = profileState.selectedRole == UserRole.provider;
    if (currentUserId == null) return;

    ref
        .read(chatActionControllerProvider.notifier)
        .fetchConversationSummary(
          conversationId: widget.conversationId,
          role: isProvider ? 'provider' : 'customer',
          profileId: currentUserId,
        )
        .then((summary) {
          if (summary != null && mounted) {
            setState(() => _summary = summary);
          }
        });
  }

  void _sendMessage() {
    final text = _messageCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _isSending = true);
    ref
        .read(chatControllerProvider.notifier)
        .sendChatMessage(conversationId: widget.conversationId, text: text)
        .then((_) {
          if (mounted) {
            setState(() => _isSending = false);
          }
        });
    _messageCtrl.clear();
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
    );
    if (xFile == null) return;

    setState(() => _isUploading = true);

    try {
      final file = File(xFile.path);
      final fileName = p.basename(xFile.path);
      final contentType = lookupMimeType(xFile.path) ?? 'image/jpeg';

      final mediaRepo = ref.read(mediaRepositoryProvider);
      final mediaFile = await mediaRepo.uploadMedia(
        entityType: MediaEntityType.chat,
        entityId: widget.conversationId,
        file: file,
        fileName: fileName,
        contentType: contentType,
      );

      if (mounted) {
        await ref
            .read(chatControllerProvider.notifier)
            .sendChatMessage(
              conversationId: widget.conversationId,
              imageUrl: mediaFile.url,
            );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Görsel gönderilemedi: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _scrollToBottomIfNearBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final max = _scrollController.position.maxScrollExtent;
      final current = _scrollController.position.pixels;
      // Only scroll if user is near bottom (within 200px)
      if (max - current < 200 || !_didInitialScroll) {
        _scrollController.animateTo(
          max,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
        _didInitialScroll = true;
      }
    });
  }

  // ── Actions ──────────────────────────────────────────────────────────────

  void _openJobDetail() {
    final effective = _summary;
    if (effective?.jobId != null) {
      context.push(RoutePaths.jobDetail, extra: effective!.jobId!);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('İş bilgisi bulunamadı.')));
    }
  }

  Future<void> _openOffersView() async {
    final effective = _summary;
    final jobId = effective?.jobId;
    if (jobId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Teklif bilgisi bulunamadı.')),
        );
      }
      return;
    }

    final jobAsync = ref.read(jobByIdProvider(jobId));
    final job = jobAsync.valueOrNull;
    if (job != null && mounted) {
      context.push(RoutePaths.jobDetail, extra: job);
    } else if (mounted) {
      context.push(RoutePaths.jobDetail, extra: jobId);
    }
  }

  Future<void> _openOfferDetail() async {
    final effective = _summary;
    if (effective == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Teklif bilgisi bulunamadı.')),
        );
      }
      return;
    }

    final profileState = ref.read(profileSetupControllerProvider);
    final currentUserId = ref.read(authControllerProvider).session?.user.id;
    final isProvider = profileState.selectedRole == UserRole.provider;

    if (!isProvider) return;

    final offer = await ref
        .read(chatActionControllerProvider.notifier)
        .fetchOfferForDetail(
          summary: effective,
          providerId: currentUserId ?? '',
        );

    if (offer != null && mounted) {
      context.push(RoutePaths.offerDetail, extra: offer);
    } else if (mounted) {
      final error = ref.read(chatActionControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Teklif bilgisi bulunamadı.')),
      );
    }
  }

  Future<void> _shareLocation() async {
    final result = await context.push<LocationResult>(
      RoutePaths.locationPicker,
      extra:
          _summary != null &&
              _summary!.jobLatitude != null &&
              _summary!.jobLongitude != null
          ? (_summary!.jobLatitude!, _summary!.jobLongitude!)
          : null,
    );

    if (result == null || !mounted) return;

    final text = ref
        .read(chatActionControllerProvider.notifier)
        .buildLocationShareMessage(result);

    ref
        .read(chatControllerProvider.notifier)
        .sendChatMessage(conversationId: widget.conversationId, text: text);
  }

  void _viewLocation() {
    final effective = _summary;
    if (effective?.jobLatitude != null && effective?.jobLongitude != null) {
      context.push(
        RoutePaths.locationView,
        extra: LocationViewExtra(
          latitude: effective!.jobLatitude!,
          longitude: effective.jobLongitude!,
          city: effective.jobCity,
          district: effective.jobDistrict,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konum bilgisi bulunamadı.')),
      );
    }
  }

  Future<void> _openAppointmentStatus() async {
    final effective = _summary;
    final jobId = effective?.jobId;
    if (jobId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Henüz randevu oluşturulmadı.')),
        );
      }
      return;
    }

    final appointment = await ref
        .read(chatActionControllerProvider.notifier)
        .fetchAppointmentForJob(jobId);

    if (appointment != null && mounted) {
      context.push(RoutePaths.appointmentDetail, extra: appointment);
    } else if (mounted) {
      final isProvider =
          ref.read(profileSetupControllerProvider).selectedRole ==
          UserRole.provider;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isProvider
                ? 'Randevu müşteri onayı sonrası görünür.'
                : 'Henüz randevu oluşturulmadı.',
          ),
        ),
      );
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    ref.listen(chatMessagesStreamProvider(widget.conversationId), (
      previous,
      next,
    ) {
      next.whenOrNull(
        data: (_) {
          ref
              .read(chatRepositoryProvider)
              .markConversationRead(widget.conversationId);
        },
      );
    });

    final messagesAsync = ref.watch(
      chatMessagesStreamProvider(widget.conversationId),
    );
    final currentUserId = ref.watch(authControllerProvider).session?.user.id;
    final isProvider =
        ref.watch(profileSetupControllerProvider).selectedRole ==
        UserRole.provider;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: _ChatHeader(
          summary: _summary,
          onTap: isProvider
              ? null
              : () async {
                  if (_summary == null) return;
                  try {
                    final result = await ref
                        .read(supabaseClientProvider)
                        .from('provider_profiles')
                        .select('id')
                        .eq('profile_id', _summary!.providerId)
                        .maybeSingle();
                    if (result != null && context.mounted) {
                      context.push(
                        RoutePaths.providerPublicProfile,
                        extra: result['id'] as String,
                      );
                    }
                  } catch (_) {}
                },
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.border.withValues(alpha: 0.45),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                if (messages.isEmpty) {
                  return const _EmptyChatState();
                }
                final orderedMessages = [...messages]
                  ..sort((a, b) => a.createdAt!.compareTo(b.createdAt!));
                return _buildMessageList(orderedMessages, currentUserId);
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _ChatErrorState(
                message: '$e',
                onRetry: () {
                  ref.invalidate(
                    chatMessagesStreamProvider(widget.conversationId),
                  );
                },
              ),
            ),
          ),
          _QuickActionsBar(
            isProvider: isProvider,
            summary: _summary,
            onJobDetail: _openJobDetail,
            onOffersView: _openOffersView,
            onOfferDetail: _openOfferDetail,
            onShareLocation: _shareLocation,
            onViewLocation: _viewLocation,
            onAppointmentStatus: _openAppointmentStatus,
          ),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildMessageList(List<Message> messages, String? currentUserId) {
    _scrollToBottomIfNearBottom();

    // Group messages by day
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.background),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        reverse: false,
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final message = messages[index];
          final isMe = message.senderId == currentUserId;

          final showDayDivider =
              index == 0 ||
              !_isSameDay(messages[index - 1].createdAt!, message.createdAt!);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDayDivider)
                _DayDivider(
                  date: message.createdAt!,
                  today: today,
                  yesterday: yesterday,
                ),
              MessageBubble(message: message, isMe: isMe),
            ],
          );
        },
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _buildInput() {
    final canSend = _messageCtrl.text.trim().isNotEmpty && !_isSending;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border.withValues(alpha: 0.55)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              tooltip: 'Görsel ekle',
              icon: _isUploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_rounded, size: 22),
              color: AppColors.primary,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surfaceVariant.withValues(
                  alpha: 0.55,
                ),
                minimumSize: const Size(40, 40),
              ),
              onPressed: _isUploading || _isSending
                  ? null
                  : _pickAndUploadImage,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _messageCtrl,
                  minLines: 1,
                  maxLines: 5,
                  enabled: !_isSending && !_isUploading,
                  decoration: const InputDecoration(
                    hintText: 'Mesaj yazın...',
                    hintStyle: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 11,
                    ),
                  ),
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    height: 1.25,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              tooltip: 'Gönder',
              icon: _isSending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.secondary,
                      ),
                    )
                  : Icon(
                      Icons.send_rounded,
                      size: 20,
                      color: canSend ? Colors.white : AppColors.textMuted,
                    ),
              style: IconButton.styleFrom(
                backgroundColor: canSend
                    ? AppColors.secondary
                    : AppColors.surfaceVariant,
                disabledBackgroundColor: AppColors.surfaceVariant,
                minimumSize: const Size(42, 42),
              ),
              onPressed: canSend ? _sendMessage : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  const _DayDivider({
    required this.date,
    required this.today,
    required this.yesterday,
  });

  final DateTime date;
  final DateTime today;
  final DateTime yesterday;

  @override
  Widget build(BuildContext context) {
    final dateDay = DateTime(date.year, date.month, date.day);
    final label = dateDay == today
        ? 'Bugün'
        : dateDay == yesterday
        ? 'Dün'
        : DateFormat('d MMMM yyyy', 'tr').format(date);

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.summary, this.onTap});

  final ConversationSummary? summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final name = summary?.otherPartyName ?? 'Servio Sohbeti';
    final subTitle = 'Sohbet';
    final jobTitle = summary?.jobTitle;

    final row = Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundImage: summary?.otherPartyAvatarUrl != null
              ? NetworkImage(summary!.otherPartyAvatarUrl!)
              : null,
          backgroundColor: AppColors.primary.withValues(alpha: 0.08),
          child: summary?.otherPartyAvatarUrl == null
              ? Text(
                  _initials(name),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                )
              : null,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                jobTitle ?? subTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: row,
      );
    }
    return row;
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }
}

class _QuickActionsBar extends StatelessWidget {
  const _QuickActionsBar({
    required this.isProvider,
    required this.summary,
    required this.onJobDetail,
    required this.onOffersView,
    required this.onOfferDetail,
    required this.onShareLocation,
    required this.onViewLocation,
    required this.onAppointmentStatus,
  });

  final bool isProvider;
  final ConversationSummary? summary;
  final VoidCallback onJobDetail;
  final VoidCallback onOffersView;
  final VoidCallback onOfferDetail;
  final VoidCallback onShareLocation;
  final VoidCallback onViewLocation;
  final VoidCallback onAppointmentStatus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.border.withValues(alpha: 0.35)),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            if (isProvider)
              _QuickActionChip(
                label: 'Teklifim',
                icon: Icons.receipt_long_rounded,
                onPressed: onOfferDetail,
              )
            else
              _QuickActionChip(
                label: 'Teklifler',
                icon: Icons.receipt_long_rounded,
                onPressed: onOffersView,
              ),
            const SizedBox(width: AppSpacing.xs),
            _QuickActionChip(
              label: 'Konum',
              icon: Icons.location_on_rounded,
              onPressed: onShareLocation,
            ),
            if (summary?.jobLatitude != null &&
                summary?.jobLongitude != null) ...[
              const SizedBox(width: AppSpacing.xs),
              _QuickActionChip(
                label: 'Harita',
                icon: Icons.map_rounded,
                onPressed: onViewLocation,
              ),
            ],
            const SizedBox(width: AppSpacing.xs),
            _QuickActionChip(
              label: 'Randevu',
              icon: Icons.calendar_today_rounded,
              onPressed: onAppointmentStatus,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.label,
    this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.9)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyChatState extends StatelessWidget {
  const _EmptyChatState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.forum_outlined,
                color: AppColors.secondary,
                size: 34,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Henüz mesaj yok.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'İlk mesajı göndererek detayları netleştirin.',
              textAlign: TextAlign.center,
              style: TextStyle(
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

class _ChatErrorState extends StatelessWidget {
  const _ChatErrorState({required this.message, required this.onRetry});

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
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }
}
