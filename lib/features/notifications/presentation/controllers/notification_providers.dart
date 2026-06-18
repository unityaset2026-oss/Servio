import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    state = state.copyWith(isLoading: true, clearFailure: true);
    try {
      final items = await _repository.getNotifications(profileId);
      state = state.copyWith(
        isLoading: false,
        items: items,
        hasMore: items.length >= 20,
      );
    } catch (e) {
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
    } catch (_) {
      // Non-blocking failure — state update is optimistic
    }
  }

  Future<void> markAllAsRead(String profileId) async {
    try {
      await _repository.markAllAsRead(profileId);
      state = state.copyWith(
        items: state.items.map((n) => n.copyWith(isRead: true)).toList(),
      );
    } catch (_) {
      // Non-blocking failure
    }
  }
}

final notificationControllerProvider =
    StateNotifierProvider<NotificationController, NotificationState>((ref) {
  return NotificationController(ref.watch(notificationRepositoryProvider));
});

final notificationUnreadCountProvider =
    FutureProvider.family<int, String>((ref, profileId) async {
  return ref.watch(notificationRepositoryProvider).getUnreadCount(profileId);
});
