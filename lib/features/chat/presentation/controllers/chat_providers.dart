import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/supabase_provider.dart';
import '../../data/chat_repository.dart';
import '../../domain/message.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(supabaseClientProvider));
});

final chatMessagesStreamProvider = StreamProvider.autoDispose
    .family<List<Message>, String>((ref, conversationId) {
      return ref.watch(chatRepositoryProvider).streamMessages(conversationId);
    });
