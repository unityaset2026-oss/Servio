import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/domain/location_result.dart';
import '../../../../shared/domain/location_view_extra.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../jobs/presentation/controllers/job_providers.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../domain/conversation_summary.dart';
import '../controllers/chat_action_controller.dart';
import '../controllers/chat_providers.dart';
import '../widgets/chat_app_bar.dart';
import '../widgets/chat_empty_states.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/chat_message_list.dart';
import '../widgets/chat_quick_actions.dart';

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
  bool _didInitialScroll = false;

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
    if (text.isEmpty) return;
    ref.read(chatActionControllerProvider.notifier).setSending(true);
    ref
        .read(chatControllerProvider.notifier)
        .sendChatMessage(conversationId: widget.conversationId, text: text)
        .then((_) {
          if (mounted) {
            ref.read(chatActionControllerProvider.notifier).setSending(false);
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

    final file = File(xFile.path);
    final fileName = p.basename(xFile.path);
    final contentType = lookupMimeType(xFile.path) ?? 'image/jpeg';

    final imageUrl = await ref
        .read(chatActionControllerProvider.notifier)
        .uploadChatImage(
          conversationId: widget.conversationId,
          file: file,
          fileName: fileName,
          contentType: contentType,
        );

    if (imageUrl != null && mounted) {
      await ref
          .read(chatControllerProvider.notifier)
          .sendChatMessage(
            conversationId: widget.conversationId,
            imageUrl: imageUrl,
          );
    } else if (mounted) {
      final error = ref.read(chatActionControllerProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _scrollToBottomIfNearBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final max = _scrollController.position.maxScrollExtent;
      final current = _scrollController.position.pixels;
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

  void _openJobDetail(ConversationSummary? summary) {
    if (summary?.jobId != null) {
      context.push(RoutePaths.jobDetail, extra: summary!.jobId!);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('İş bilgisi bulunamadı.')));
    }
  }

  Future<void> _openOffersView(ConversationSummary? summary) async {
    final jobId = summary?.jobId;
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

  Future<void> _openOfferDetail(ConversationSummary? summary) async {
    if (summary == null) {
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
          summary: summary,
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

  Future<void> _shareLocation(ConversationSummary? summary) async {
    final result = await context.push<LocationResult>(
      RoutePaths.locationPicker,
      extra:
          summary != null &&
              summary.jobLatitude != null &&
              summary.jobLongitude != null
          ? (summary.jobLatitude!, summary.jobLongitude!)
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

  void _viewLocation(ConversationSummary? summary) {
    if (summary?.jobLatitude != null && summary?.jobLongitude != null) {
      context.push(
        RoutePaths.locationView,
        extra: LocationViewExtra(
          latitude: summary!.jobLatitude!,
          longitude: summary.jobLongitude!,
          city: summary.jobCity,
          district: summary.jobDistrict,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konum bilgisi bulunamadı.')),
      );
    }
  }

  Future<void> _openAppointmentStatus(ConversationSummary? summary) async {
    final jobId = summary?.jobId;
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
    final actionState = ref.watch(chatActionControllerProvider);
    final isUploading = actionState.isUploading;
    final isSending = actionState.isSending;

    final summaryProvider = widget.summary;
    ConversationSummary? effectiveSummary = summaryProvider;
    if (effectiveSummary == null && currentUserId != null) {
      final summaryAsync = ref.watch(conversationSummaryProvider((
        conversationId: widget.conversationId,
        role: isProvider ? 'provider' : 'customer',
        profileId: currentUserId,
      )));
      effectiveSummary = summaryAsync.valueOrNull;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: ChatAppBar(
          summary: effectiveSummary,
          onTap: isProvider
              ? null
              : () async {
                  if (effectiveSummary == null) return;
                  final providerProfileId = await ref
                      .read(chatActionControllerProvider.notifier)
                      .resolveProviderProfileId(effectiveSummary.providerId);
                  if (providerProfileId != null && context.mounted) {
                    context.push(
                      RoutePaths.providerPublicProfile,
                      extra: providerProfileId,
                    );
                  }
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
                  return const ChatEmptyState();
                }
                final orderedMessages = [...messages]
                  ..sort((a, b) => a.createdAt!.compareTo(b.createdAt!));
                return ChatMessageList(
                  messages: orderedMessages,
                  currentUserId: currentUserId,
                  scrollController: _scrollController,
                  onScrollToBottom: _scrollToBottomIfNearBottom,
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ChatErrorState(
                message: '$e',
                onRetry: () {
                  ref.invalidate(
                    chatMessagesStreamProvider(widget.conversationId),
                  );
                },
              ),
            ),
          ),
          ChatQuickActionsBar(
            isProvider: isProvider,
            summary: effectiveSummary,
            onJobDetail: () => _openJobDetail(effectiveSummary),
            onOffersView: () => _openOffersView(effectiveSummary),
            onOfferDetail: () => _openOfferDetail(effectiveSummary),
            onShareLocation: () => _shareLocation(effectiveSummary),
            onViewLocation: () => _viewLocation(effectiveSummary),
            onAppointmentStatus: () => _openAppointmentStatus(effectiveSummary),
          ),
          ChatInputBar(
            messageCtrl: _messageCtrl,
            isUploading: isUploading,
            isSending: isSending,
            onSend: _sendMessage,
            onPickImage: _pickAndUploadImage,
            onChanged: () => setState(() {}),
          ),
        ],
      ),
    );
  }
}
