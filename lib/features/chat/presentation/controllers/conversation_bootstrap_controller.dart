import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../chat/data/chat_repository.dart';
import '../../../chat/domain/conversation.dart';
import '../../../chat/presentation/controllers/chat_providers.dart';

class ConversationBootstrapController
    extends StateNotifier<AsyncValue<Conversation?>> {
  ConversationBootstrapController(this._repository)
    : super(const AsyncValue.data(null));

  final ChatRepository _repository;

  Future<Conversation?> openConversation({
    required String jobId,
    required String providerId,
  }) async {
    if (!mounted) return null;
    state = const AsyncValue.loading();
    try {
      final conversation = await _repository.getOrCreateConversationForJob(
        jobId: jobId,
        providerId: providerId,
      );
      if (!mounted) return conversation;
      state = AsyncValue.data(conversation);
      return conversation;
    } catch (e, st) {
      if (!mounted) return null;
      state = AsyncValue.error(e, st);
      return null;
    }
  }
}

final conversationBootstrapControllerProvider =
    StateNotifierProvider.autoDispose<
      ConversationBootstrapController,
      AsyncValue<Conversation?>
    >((ref) {
      return ConversationBootstrapController(ref.watch(chatRepositoryProvider));
    });
