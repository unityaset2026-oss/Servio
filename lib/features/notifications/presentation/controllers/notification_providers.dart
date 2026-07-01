import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_entry.dart';
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../data/notification_repository.dart';
import '../../domain/notification_item.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(supabaseClientProvider));
});

class NotificationState {
  const NotificationState({
    this.items = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.failure,
  });

  final List<NotificationItem> items;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final bool hasMore;
  final Object? failure;

  NotificationState copyWith({
    List<NotificationItem>? items,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? hasMore,
    Object? failure,
    bool clearFailure = false,
  }) {
    return NotificationState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}

class NotificationController extends StateNotifier<NotificationState> {
  NotificationController(this._repository) : super(const NotificationState());

  final NotificationRepository _repository;

  Future<void> loadNotifications(String profileId) async {
    final cacheKey = '${CachePolicy.prefixNotifications}:$profileId';
    final CacheEntry<List<NotificationItem>>? cached =
        await HiveCacheStore.readList<NotificationItem>(
          key: cacheKey,
          fromJson: NotificationItem.fromJson,
          ttl: CachePolicy.ttlNotifications,
        );
    if (cached != null && !cached.isExpired(CachePolicy.ttlNotifications)) {
      state = state.copyWith(
        isLoading: false,
        items: cached.data,
        hasMore: cached.data.length >= 20,
      );
    }

    if (state.items.isEmpty) {
      state = state.copyWith(isLoading: true, clearFailure: true);
    } else {
      state = state.copyWith(clearFailure: true);
    }
    try {
      final items = await _repository.getNotifications(profileId);
      state = state.copyWith(
        isLoading: false,
        items: items,
        hasMore: items.length >= 20,
      );
      await HiveCacheStore.writeList(
        key: cacheKey,
        toJson: (n) => n.toJson(),
        data: items,
      );
    } catch (e) {
      if (state.items.isNotEmpty) {
        state = state.copyWith(isLoading: false);
        return;
      }
      if (cached != null) {
        state = state.copyWith(
          isLoading: false,
          items: cached.data,
          hasMore: cached.data.length >= 20,
        );
        return;
      }
      state = state.copyWith(isLoading: false, failure: e);
    }
  }

  Future<void> refresh(String profileId) async {
    state = state.copyWith(isRefreshing: true, clearFailure: true);
    try {
      final items = await _repository.getNotifications(profileId);
      state = state.copyWith(
        isRefreshing: false,
        items: items,
        hasMore: items.length >= 20,
      );
      await HiveCacheStore.writeList(
        key: '${CachePolicy.prefixNotifications}:$profileId',
        toJson: (n) => n.toJson(),
        data: items,
      );
    } catch (e) {
      state = state.copyWith(isRefreshing: false, failure: e);
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _repository.markAsRead(notificationId);
      state = state.copyWith(
        items: state.items.map((n) {
          if (n.id == notificationId) {
            return n.copyWith(isRead: true);
          }
          return n;
        }).toList(),
      );
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixNotifications);
    } catch (e) {
      debugPrint('Notifications: markAsRead failed for $notificationId: $e');
    }
  }

  Future<void> markAllAsRead(String profileId) async {
    try {
      await _repository.markAllAsRead(profileId);
      state = state.copyWith(
        items: state.items.map((n) => n.copyWith(isRead: true)).toList(),
      );
      await HiveCacheStore.clear(
        '${CachePolicy.prefixNotifications}:$profileId',
      );
    } catch (e) {
      debugPrint('Notifications: markAllAsRead failed for $profileId: $e');
    }
  }
}

final notificationControllerProvider =
    StateNotifierProvider<NotificationController, NotificationState>((ref) {
      return NotificationController(ref.watch(notificationRepositoryProvider));
    });

final notificationUnreadCountProvider = FutureProvider.family<int, String>((
  ref,
  profileId,
) async {
  return ref.watch(notificationRepositoryProvider).getUnreadCount(profileId);
});
