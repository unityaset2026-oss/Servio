import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/conversation.dart';
import '../domain/conversation_summary.dart';
import '../domain/message.dart';

class ChatRepository {
  const ChatRepository(this._supabase);

  static const _conversationColumns =
      'id, job_id, customer_id, provider_id, last_message_text, '
      'last_message_at, created_at';
  static const _messageColumns =
      'id, conversation_id, sender_id, text, image_url, is_read, created_at';

  final SupabaseClient _supabase;

  Future<Conversation> createConversation(Conversation conversation) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.createConversation',
      () async {
        final response = await _supabase
            .from('conversations')
            .insert(conversation.toJson())
            .select(_conversationColumns)
            .single();
        return Conversation.fromJson(response);
      },
    );
  }

  Future<Conversation> getOrCreateConversationForJob({
    required String jobId,
    required String providerId,
  }) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.getOrCreateConversationForJob',
      () async {
        final response = await _supabase.rpc(
          'get_or_create_conversation_for_job',
          params: {
            'p_job_id': jobId,
            'p_provider_id': providerId,
          },
        );
        return Conversation.fromJson(response);
      },
    );
  }

  @Deprecated('Use getMyConversations instead')
  Future<List<Conversation>> getCustomerConversations(
    String customerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.getCustomerConversations',
      () async {
        final response = await _supabase
            .from('conversations')
            .select(_conversationColumns)
            .eq('customer_id', customerId)
            .order('last_message_at', ascending: false)
            .range(page.from, page.to);
        return response.map(Conversation.fromJson).toList();
      },
    );
  }

  @Deprecated('Use getMyConversations instead')
  Future<List<Conversation>> getProviderConversations(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.getProviderConversations',
      () async {
        final response = await _supabase
            .from('conversations')
            .select(_conversationColumns)
            .eq('provider_id', providerId)
            .order('last_message_at', ascending: false)
            .range(page.from, page.to);
        return response.map(Conversation.fromJson).toList();
      },
    );
  }

  Future<List<ConversationSummary>> getMyConversations({
    required String role,
    required String profileId,
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.getMyConversations',
      () async {
        final response = await _supabase.rpc(
          'get_my_conversations',
          params: {
            'p_role': role,
            'p_profile_id': profileId,
            'p_from': page.from,
            'p_to': page.to,
          },
        );
        return (response as List)
            .map(
                (j) => ConversationSummary.fromJson(j as Map<String, dynamic>))
            .toList();
      },
    );
  }

  @Deprecated('Use sendChatMessage instead')
  Future<Message> sendMessage(Message message) async {
    return SupabaseErrorMapper.guard('ChatRepository.sendMessage', () async {
      final response = await _supabase
          .from('messages')
          .insert(message.toJson())
          .select(_messageColumns)
          .single();
      return Message.fromJson(response);
    });
  }

  Future<Message> sendChatMessage({
    required String conversationId,
    String? text,
    String? imageUrl,
  }) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.sendChatMessage',
      () async {
        final response = await _supabase.rpc(
          'send_chat_message',
          params: {
            'p_conversation_id': conversationId,
            'p_text': text,
            'p_image_url': imageUrl,
          },
        );
        return Message.fromJson(response as Map<String, dynamic>);
      },
    );
  }

  Future<List<Message>> getMessages(
    String conversationId, {
    PageRequest page = const PageRequest(pageSize: 50),
  }) async {
    return SupabaseErrorMapper.guard('ChatRepository.getMessages', () async {
      final response = await _supabase
          .from('messages')
          .select(_messageColumns)
          .eq('conversation_id', conversationId)
          .order('created_at', ascending: false)
          .range(page.from, page.to);
      return response.map(Message.fromJson).toList();
    });
  }

  Future<void> markConversationRead(String conversationId) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.markConversationRead',
      () async {
        await _supabase.rpc(
          'mark_conversation_read',
          params: {'p_conversation_id': conversationId},
        );
      },
    );
  }

  Stream<List<Message>> streamMessages(String conversationId) {
    return _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at')
        .map((rows) => rows.map(Message.fromJson).toList());
  }
}
