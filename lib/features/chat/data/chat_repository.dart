import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../notifications/data/notification_repository.dart';
import '../domain/conversation.dart';
import '../domain/conversation_summary.dart';
import '../domain/message.dart';

class ChatRepository {
  const ChatRepository(this._supabase, [this._notificationRepo]);

  static const _conversationColumns =
      'id, job_id, customer_id, provider_id, last_message_text, '
      'last_message_at, created_at';
  static const _messageColumns =
      'id, conversation_id, sender_id, text, image_url, is_read, '
      'created_at, edited_at, deleted_at, deleted_by';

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
          params: {'p_job_id': jobId, 'p_provider_id': providerId},
        );
        return Conversation.fromJson(response);
      },
    );
  }

  Future<Conversation> getOrCreateDirectConversation({
    required String customerId,
    required String providerId,
  }) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.getOrCreateDirectConversation',
      () async {
        final response = await _supabase.rpc(
          'get_or_create_direct_conversation',
          params: {
            'p_customer_id': customerId,
            'p_provider_id': providerId,
          },
        );
        return Conversation.fromJson(response);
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
        final list = response as List;
        return list
            .map((j) => ConversationSummary.fromJson(j as Map<String, dynamic>))
            .toList();
      },
    );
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

    await _dispatchMessageNotification(message);

    return message;
  }

  Future<void> _dispatchMessageNotification(Message message) async {
    final notificationRepo = _notificationRepo;
    if (notificationRepo == null) return;

    try {
      final conversation = await _supabase
          .from('conversations')
          .select('customer_id, provider_id')
          .eq('id', message.conversationId)
          .single();

      final customerId = conversation['customer_id'] as String?;
      final providerId = conversation['provider_id'] as String?;
      if (customerId == null || providerId == null) return;

      final providerProfile = await _supabase
          .from('provider_profiles')
          .select('profile_id')
          .eq('id', providerId)
          .single();
      final providerProfileId = providerProfile['profile_id'] as String?;
      if (providerProfileId == null) return;

      final recipientProfileId = message.senderId == customerId
          ? providerProfileId
          : message.senderId == providerProfileId
          ? customerId
          : null;
      if (recipientProfileId == null ||
          recipientProfileId == message.senderId) {
        return;
      }

      await notificationRepo.dispatchNotification(
        recipientProfileId: recipientProfileId,
        title: 'Yeni Mesaj',
        body: message.text?.trim().isNotEmpty == true
            ? message.text!.trim()
            : 'Görsel gönderildi',
        data: {
          'type': 'message',
          'conversation_id': message.conversationId,
          'message_id': message.id,
        },
      );
    } catch (error) {
      debugPrint(
        'ChatRepository: message notification dispatch skipped: $error',
      );
      // Notification delivery must not block the message flow.
    }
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

  Future<Message> updateMessage({
    required String messageId,
    required String text,
  }) async {
    return SupabaseErrorMapper.guard('ChatRepository.updateMessage', () async {
      final response = await _supabase.rpc(
        'update_chat_message',
        params: {'p_message_id': messageId, 'p_text': text},
      );
      return Message.fromJson(response as Map<String, dynamic>);
    });
  }

  Future<Message> deleteMessage({required String messageId}) async {
    return SupabaseErrorMapper.guard('ChatRepository.deleteMessage', () async {
      final response = await _supabase.rpc(
        'delete_chat_message',
        params: {'p_message_id': messageId},
      );
      return Message.fromJson(response as Map<String, dynamic>);
    });
  }

  Future<void> deleteConversationForMe({required String conversationId}) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.deleteConversationForMe',
      () async {
        await _supabase.rpc(
          'delete_conversation_for_me',
          params: {'p_conversation_id': conversationId},
        );
      },
    );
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
        .order('created_at', ascending: false)
        .map((rows) => rows.map(Message.fromJson).toList());
  }

  Stream<List<Message>> watchVisibleMessages() {
    return _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(Message.fromJson).toList());
  }

  Future<ConversationSummary> getConversationSummary(
    String conversationId, {
    required String role,
    required String profileId,
  }) async {
    return SupabaseErrorMapper.guard(
      'ChatRepository.getConversationSummary',
      () async {
        final results = await _supabase.rpc(
          'get_my_conversations',
          params: {
            'p_role': role,
            'p_profile_id': profileId,
            'p_from': 0,
            'p_to': 99,
          },
        );
        final list = (results as List)
            .map((j) => ConversationSummary.fromJson(j as Map<String, dynamic>))
            .toList();
        final match = list.where((s) => s.id == conversationId).firstOrNull;
        if (match != null) return match;
        throw Exception('Conversation not found');
      },
    );
  }

  Stream<void> watchConversations({
    required String role,
    required String profileId,
  }) async* {
    if (role == 'customer') {
      yield* _supabase
          .from('conversations')
          .stream(primaryKey: ['id'])
          .eq('customer_id', profileId)
          .map((_) {});
      return;
    }

    final providerRow = await _supabase
        .from('provider_profiles')
        .select('id')
        .eq('profile_id', profileId)
        .maybeSingle();
    if (providerRow == null) return;

    yield* _supabase
        .from('conversations')
        .stream(primaryKey: ['id'])
        .eq('provider_id', providerRow['id'] as String)
        .map((_) {});
  }
}
