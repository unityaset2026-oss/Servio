import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/notification_item.dart';
import '../domain/notification_token.dart';

class NotificationRepository {
  const NotificationRepository(this._supabase);

  static const _notificationColumns =
      'id, profile_id, title, body, data, is_read, created_at';

  final SupabaseClient _supabase;

  Future<void> registerToken(NotificationToken token) async {
    return SupabaseErrorMapper.guard(
      'NotificationRepository.registerToken',
      () async {
        final json = Map<String, dynamic>.from(token.toJson());
        json.remove('id'); // Let DB generate UUID on insert
        json.removeWhere((_, value) => value == null);
        await _supabase
            .from('notification_tokens')
            .upsert(json, onConflict: 'profile_id, fcm_token');
      },
    );
  }

  Future<List<NotificationItem>> getNotifications(
    String profileId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'NotificationRepository.getNotifications',
      () async {
        final response = await _supabase
            .from('notifications')
            .select(_notificationColumns)
            .eq('profile_id', profileId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(NotificationItem.fromJson).toList();
      },
    );
  }

  Future<void> markAsRead(String notificationId) async {
    return SupabaseErrorMapper.guard(
      'NotificationRepository.markAsRead',
      () async {
        await _supabase
            .from('notifications')
            .update({'is_read': true})
            .eq('id', notificationId);
      },
    );
  }

  Future<void> markAllAsRead(String profileId) async {
    return SupabaseErrorMapper.guard(
      'NotificationRepository.markAllAsRead',
      () async {
        await _supabase
            .from('notifications')
            .update({'is_read': true})
            .eq('profile_id', profileId)
            .eq('is_read', false);
      },
    );
  }

  Future<int> getUnreadCount(String profileId) async {
    return SupabaseErrorMapper.guard(
      'NotificationRepository.getUnreadCount',
      () async {
        final response = await _supabase
            .from('notifications')
            .select(_notificationColumns)
            .eq('profile_id', profileId)
            .eq('is_read', false);
        return response.length;
      },
    );
  }

  Future<void> dispatchNotification({
    required String recipientProfileId,
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    await SupabaseErrorMapper.guard(
      'NotificationRepository.dispatchNotification',
      () async {
        final response = await _supabase.functions.invoke(
          'send-notification',
          body: {
            'recipient_profile_id': recipientProfileId,
            'title': title,
            'body': body,
            'data': data,
          },
        );
        debugPrint(
          'Notification dispatch response: status=${response.status} '
          'data=${response.data}',
        );
      },
    );
  }
}
