import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../notifications/data/notification_repository.dart';
import '../domain/conversation.dart';
import '../domain/conversation_summary.dart';
import '../domain/message.dart';

class ChatRepository {
  const ChatRepository(
    this._supabase, {
    NotificationRepository? notificationRepo,
  }) : _notificationRepo = notificationRepo;

  static const _conversationColumns =
      'id, job_id, customer_id, provider_id, last_message_text, '
      'last_message_at, created_at';
  static const _messageColumns =
      'id, conversation_id, sender_id, text, image_url, is_read, created_at';

  final SupabaseClient _supabase;
  final NotificationRepository? _notificationRepo;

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
    final message = await SupabaseErrorMapper.guard(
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

    // Dispatch push notification to the other party
    if (_notificationRepo != null) {
      _dispatchMessageNotification(conversationId, text, message.id);
    }

    return message;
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

  Future<void> _dispatchMessageNotification(
    String conversationId,
    String? text,
    String messageId,
  ) async {
    try {
      final response = await _supabase
          .from('conversations')
          .select('customer_id, provider_id')
          .eq('id', conversationId)
          .single();

      final customerId = response['customer_id'] as String;
      final providerId = response['provider_id'] as String;

      final currentUserId = _supabase.auth.currentUser?.id;
      if (currentUserId == null) return;

      String? recipientId;
      if (currentUserId == customerId) {
        // Notify provider — resolve provider_profiles.id to profiles.id
        final pp = await _supabase
            .from('provider_profiles')
            .select('profile_id')
            .eq('id', providerId)
            .single();
        recipientId = pp['profile_id'] as String?;
      } else {
        // Notify customer — customer_id IS profiles.id
        recipientId = customerId;
      }

      if (recipientId == null) return;

      await _notificationRepo!.dispatchNotification(
        recipientProfileId: recipientId,
        title: 'Yeni Mesaj',
        body: text ?? 'Görsel gönderildi',
        data: {
          'type': 'message',
          'conversation_id': conversationId,
          'message_id': messageId,
        },
      );
    } catch (_) {
      // Fire-and-forget — do not block main flow
    }
  }
}
