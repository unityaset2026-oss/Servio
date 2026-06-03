import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/notification_item.dart';
import '../domain/notification_token.dart';

class NotificationRepository {
  const NotificationRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<void> registerToken(NotificationToken token) async {
    await _supabase.from('notification_tokens').upsert(token.toJson());
  }

  Future<List<NotificationItem>> getNotifications(String profileId) async {
    final response = await _supabase
        .from('notifications')
        .select()
        .eq('profile_id', profileId)
        .order('created_at', ascending: false);
    return response.map(NotificationItem.fromJson).toList();
  }

  Future<void> markAsRead(String notificationId) async {
    await _supabase
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }
}
