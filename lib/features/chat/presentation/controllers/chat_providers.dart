import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/page_request.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/chat_repository.dart';
import '../../domain/conversation.dart';
import '../../domain/message.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(supabaseClientProvider));
});

final chatMessagesStreamProvider = StreamProvider.autoDispose
    .family<List<Message>, String>((ref, conversationId) {
      return ref.watch(chatRepositoryProvider).streamMessages(conversationId);
    });

final chatControllerProvider =
    StateNotifierProvider<ChatController, ChatControllerState>((ref) {
      return ChatController(ref.watch(chatRepositoryProvider));
    });

final customerConversationsProvider =
    FutureProvider.family<List<Conversation>, String>((ref, customerId) async {
      return ref.watch(chatRepositoryProvider).getCustomerConversations(customerId);
    });

final providerConversationsProvider =
    FutureProvider.family<List<Conversation>, String>((ref, providerId) async {
      return ref.watch(chatRepositoryProvider).getProviderConversations(providerId);
    });

class ChatControllerState {
  const ChatControllerState({
    this.isLoading = false,
    this.conversations = const <Conversation>[],
    this.messages = const <Message>[],
    this.error,
  });

  final bool isLoading;
  final List<Conversation> conversations;
  final List<Message> messages;
  final Object? error;

  ChatControllerState copyWith({
    bool? isLoading,
    List<Conversation>? conversations,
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

  Future<void> loadCustomerConversations(
    String customerId, {
    PageRequest page = const PageRequest(),
  }) {
    return _loadConversations(
      () => _repository.getCustomerConversations(customerId, page: page),
    );
  }

  Future<void> loadProviderConversations(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) {
    return _loadConversations(
      () => _repository.getProviderConversations(providerId, page: page),
    );
  }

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

  Future<Message?> sendMessage(Message message) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final sentMessage = await _repository.sendMessage(message);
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

  Future<void> _loadConversations(
    Future<List<Conversation>> Function() operation,
  ) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final conversations = await operation();
      state = state.copyWith(isLoading: false, conversations: conversations);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
    }
  }
}
