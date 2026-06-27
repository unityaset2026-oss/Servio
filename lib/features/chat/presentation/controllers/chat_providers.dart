import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/page_request.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../../notifications/presentation/controllers/notification_providers.dart';
import '../../data/chat_repository.dart';
import '../../domain/conversation_summary.dart';
import '../../domain/message.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(notificationRepositoryProvider),
  );
});

final chatMessagesStreamProvider = StreamProvider.autoDispose
    .family<List<Message>, String>((ref, conversationId) {
      return ref.watch(chatRepositoryProvider).streamMessages(conversationId);
    });

final chatControllerProvider =
    StateNotifierProvider<ChatController, ChatControllerState>((ref) {
      return ChatController(ref.watch(chatRepositoryProvider));
    });

final conversationSummariesProvider = StreamProvider.autoDispose
    .family<List<ConversationSummary>, ({String role, String profileId})>((
      ref,
      params,
    ) async* {
      final repo = ref.watch(chatRepositoryProvider);
      final refreshController = StreamController<void>();

      late final StreamSubscription<void> conversationSubscription;
      late final StreamSubscription<List<Message>> messageSubscription;

      void requestRefresh() {
        if (!refreshController.isClosed) refreshController.add(null);
      }

      conversationSubscription = repo
          .watchConversations(role: params.role, profileId: params.profileId)
          .listen((_) => requestRefresh());

      messageSubscription = repo.watchVisibleMessages().listen(
        (_) => requestRefresh(),
        onError: (_) {},
      );

      ref.onDispose(() {
        conversationSubscription.cancel();
        messageSubscription.cancel();
        refreshController.close();
      });

      yield await repo.getMyConversations(
        role: params.role,
        profileId: params.profileId,
      );

      await for (final _ in refreshController.stream) {
        try {
          yield await repo.getMyConversations(
            role: params.role,
            profileId: params.profileId,
          );
        } catch (_) {
          // Silently keep previous data on transient fetch errors
        }
      }
    });

final conversationSummaryProvider = FutureProvider.autoDispose
    .family<
      ConversationSummary?,
      ({String conversationId, String role, String profileId})
    >((ref, params) async {
      final repo = ref.watch(chatRepositoryProvider);
      return repo.getConversationSummary(
        params.conversationId,
        role: params.role,
        profileId: params.profileId,
      );
    });

class ChatControllerState {
  const ChatControllerState({
    this.isLoading = false,
    this.conversations = const <ConversationSummary>[],
    this.messages = const <Message>[],
    this.error,
  });

  final bool isLoading;
  final List<ConversationSummary> conversations;
  final List<Message> messages;
  final Object? error;

  ChatControllerState copyWith({
    bool? isLoading,
    List<ConversationSummary>? conversations,
    List<Message>? messages,
    Object? error,
    bool clearError = false,
  }) {
    return ChatControllerState(
      isLoading: isLoading ?? this.isLoading,
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class ChatController extends StateNotifier<ChatControllerState> {
  ChatController(this._repository) : super(const ChatControllerState());

  final ChatRepository _repository;

  Future<void> loadMessages(
    String conversationId, {
    PageRequest page = const PageRequest(pageSize: 50),
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final messages = await _repository.getMessages(
        conversationId,
        page: page,
      );
      state = state.copyWith(isLoading: false, messages: messages);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
    }
  }

  Future<Message?> sendChatMessage({
    required String conversationId,
    String? text,
    String? imageUrl,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final sentMessage = await _repository.sendChatMessage(
        conversationId: conversationId,
        text: text,
        imageUrl: imageUrl,
      );
      state = state.copyWith(
        isLoading: false,
        messages: [...state.messages, sentMessage],
      );
      return sentMessage;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
      return null;
    }
  }

  Future<void> updateMessage({
    required String messageId,
    required String text,
  }) async {
    state = state.copyWith(clearError: true);
    try {
      final updated = await _repository.updateMessage(
        messageId: messageId,
        text: text,
      );
      state = state.copyWith(
        messages: state.messages
            .map((m) => m.id == updated.id ? updated : m)
            .toList(),
      );
    } catch (error) {
      state = state.copyWith(error: repositoryExceptionFromObject(error));
    }
  }

  Future<void> deleteMessage({required String messageId}) async {
    state = state.copyWith(clearError: true);
    try {
      final deleted = await _repository.deleteMessage(messageId: messageId);
      state = state.copyWith(
        messages: state.messages
            .map((m) => m.id == deleted.id ? deleted : m)
            .toList(),
      );
    } catch (error) {
      state = state.copyWith(error: repositoryExceptionFromObject(error));
    }
  }
}
