import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../media/data/media_repository.dart';
import '../../../media/domain/media_entity_type.dart';
import '../../domain/conversation_summary.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(chatRepositoryProvider)
          .markConversationRead(widget.conversationId);
    });
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageCtrl.text.trim();
    if (text.isNotEmpty) {
      ref
          .read(chatControllerProvider.notifier)
          .sendChatMessage(conversationId: widget.conversationId, text: text);
      _messageCtrl.clear();
    }
  }

  Future<void> _editMessage(String messageId, String currentText) async {
    final controller = TextEditingController(text: currentText);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Mesajı Düzenle'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Mesajınızı düzenleyin...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      ref.read(chatControllerProvider.notifier).updateMessage(
            messageId: messageId,
            text: result,
          );
    }
  }

  Future<void> _deleteMessage(String messageId) async {
    ref.read(chatControllerProvider.notifier).deleteMessage(
          messageId: messageId,
        );
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
    );
    if (xFile == null) return; // User cancelled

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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Görsel gönderilemedi.')));
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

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
        ref.watch(authControllerProvider).session?.user.role.name == 'provider';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: _ChatHeader(summary: widget.summary),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        actions: [
          IconButton(
            tooltip: 'İş detayı',
            icon: const Icon(Icons.assignment_outlined),
            onPressed: () {},
          ),
        ],
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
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
                _scrollToBottom();
                return DecoratedBox(
                  decoration: const BoxDecoration(color: AppColors.background),
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.xs),
                      const _DayDivider(),
                      Expanded(
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.sm,
                            AppSpacing.md,
                            AppSpacing.md,
                          ),
                          reverse: false,
                          itemCount: orderedMessages.length,
                          itemBuilder: (context, index) {
                            final message = orderedMessages[index];
                            final isMe = message.senderId == currentUserId;
                            return MessageBubble(
                              message: message,
                              isMe: isMe,
                              onEdit: isMe && message.deletedAt == null
                                  ? () => _editMessage(
                                        message.id,
                                        message.text ?? '',
                                      )
                                  : null,
                              onDelete: isMe && message.deletedAt == null
                                  ? () => _deleteMessage(message.id)
                                  : null,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _ChatErrorState(message: '$e'),
            ),
          ),
          _QuickActionsBar(isProvider: isProvider),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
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
                  : const Icon(Icons.add_rounded, size: 24),
              color: AppColors.primary,
              onPressed: _isUploading ? null : _pickAndUploadImage,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.9),
                  ),
                ),
                child: TextField(
                  controller: _messageCtrl,
                  minLines: 1,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Mesaj yazın...',
                    hintStyle: TextStyle(color: AppColors.textMuted),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 12,
                    ),
                  ),
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 14.5,
                    height: 1.25,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              tooltip: 'Gönder',
              icon: const Icon(Icons.send_rounded, size: 21),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                minimumSize: const Size(44, 44),
              ),
              onPressed: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.summary});

  final ConversationSummary? summary;

  @override
  Widget build(BuildContext context) {
    final name = summary?.otherPartyName ?? 'Servio Sohbeti';

    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundImage: summary?.otherPartyAvatarUrl != null
              ? NetworkImage(summary!.otherPartyAvatarUrl!)
              : null,
          backgroundColor: AppColors.primary.withValues(alpha: 0.08),
          child: summary?.otherPartyAvatarUrl == null
              ? Text(
                  _initials(name),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                )
              : null,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.verified_rounded,
                    color: AppColors.tertiary,
                    size: 14,
                  ),
                ],
              ),
              const SizedBox(height: 1),
              const Text(
                'Çevrimiçi',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ],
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

class _DayDivider extends StatelessWidget {
  const _DayDivider();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: const Text(
          'Bugün',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _QuickActionsBar extends StatelessWidget {
  const _QuickActionsBar({required this.isProvider});

  final bool isProvider;

  @override
  Widget build(BuildContext context) {
    final primaryAction = isProvider ? 'Teklif Detayı' : 'Teklifleri Gör';
    final secondaryAction = isProvider ? 'Konumu Paylaş' : 'Konum Paylaş';
    final tertiaryAction = isProvider ? 'Ödeme Durumu' : 'Randevu Durumu';

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _QuickActionChip(label: primaryAction),
            const SizedBox(width: AppSpacing.xs),
            _QuickActionChip(label: secondaryAction, icon: Icons.location_on),
            const SizedBox(width: AppSpacing.xs),
            _QuickActionChip(label: tertiaryAction),
          ],
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      visualDensity: VisualDensity.compact,
      avatar: icon != null ? Icon(icon, size: 14) : null,
      label: Text(label),
      labelStyle: const TextStyle(
        color: AppColors.text,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
      backgroundColor: AppColors.surfaceVariant.withValues(alpha: 0.7),
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      onPressed: () {},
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
  const _ChatErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.error.withValues(alpha: 0.18)),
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
      ),
    );
  }
}
