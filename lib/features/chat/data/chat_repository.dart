import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/conversation.dart';
import '../domain/message.dart';

class ChatRepository {
  const ChatRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<Conversation> createConversation(Conversation conversation) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.createConversation',
      () async {
        final response = await _supabase
            .from('conversations')
            .insert(conversation.toJson())
            .select()
            .single();
        return Conversation.fromJson(response);
      },
    );
  }

  Future<List<Conversation>> getCustomerConversations(String customerId) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.getCustomerConversations',
      () async {
        final response = await _supabase
            .from('conversations')
            .select()
            .eq('customer_id', customerId)
            .order('last_message_at', ascending: false);
        return response.map(Conversation.fromJson).toList();
      },
    );
  }

  Future<List<Conversation>> getProviderConversations(String providerId) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.getProviderConversations',
      () async {
        final response = await _supabase
            .from('conversations')
            .select()
            .eq('provider_id', providerId)
            .order('last_message_at', ascending: false);
        return response.map(Conversation.fromJson).toList();
      },
    );
  }

  Future<Message> sendMessage(Message message) async {
    return SupabaseErrorMapper.guard('ChatRepository.sendMessage', () async {
      final response = await _supabase
          .from('messages')
          .insert(message.toJson())
          .select()
          .single();
      return Message.fromJson(response);
    });
  }

  Future<List<Message>> getMessages(
    String conversationId, {
    int limit = 50,
  }) async {
    return SupabaseErrorMapper.guard('ChatRepository.getMessages', () async {
      final response = await _supabase
          .from('messages')
          .select()
          .eq('conversation_id', conversationId)
          .order('created_at', ascending: false)
          .limit(limit);
      return response.map(Message.fromJson).toList();
    });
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
