import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../../features/catalog/presentation/screens/customer_home_screen.dart';
import '../../features/catalog/presentation/screens/provider_home_screen.dart';
import '../../features/chat/domain/conversation_summary.dart';
import '../../features/chat/presentation/screens/conversations_screen.dart';
import '../../features/chat/presentation/screens/chat_detail_screen.dart';
import '../../features/reviews/presentation/screens/review_create_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../shared/domain/location_view_extra.dart';
import '../../shared/widgets/location_picker_screen.dart';

final List<GoRoute> miscRoutes = [
  GoRoute(
    path: RoutePaths.home,
    name: 'home',
    builder: (context, state) => const CustomerHomeScreen(),
  ),
  GoRoute(
    path: RoutePaths.providerHome,
    name: 'provider-home',
    builder: (context, state) => const ProviderHomeScreen(),
  ),
  GoRoute(
    path: RoutePaths.conversations,
    name: 'conversations',
    builder: (context, state) => const ConversationsScreen(),
  ),
  GoRoute(
    path: RoutePaths.notifications,
    name: 'notifications',
    builder: (context, state) => const NotificationsScreen(),
  ),
  GoRoute(
    path: RoutePaths.chatDetail,
    name: 'chat-detail',
    builder: (context, state) {
      final extra = state.extra;
      if (extra is ConversationSummary) {
        return ChatDetailScreen(conversationId: extra.id, summary: extra);
      }
      if (extra is! String) {
        return const Scaffold(body: Center(child: Text('Sohbet bulunamadı.')));
      }
      return ChatDetailScreen(conversationId: extra);
    },
  ),
  GoRoute(
    path: RoutePaths.locationPicker,
    name: 'location-picker',
    builder: (context, state) {
      final extra = state.extra;
      if (extra is (double, double)) {
        return LocationPickerScreen(
          initialLatitude: extra.$1,
          initialLongitude: extra.$2,
        );
      }
      return const LocationPickerScreen();
    },
  ),
  GoRoute(
    path: RoutePaths.locationView,
    name: 'location-view',
    builder: (context, state) {
      final extra = state.extra;
      if (extra is LocationViewExtra) {
        return LocationPickerScreen(
          initialLatitude: extra.latitude,
          initialLongitude: extra.longitude,
          readOnly: true,
          initialCity: extra.city,
          initialDistrict: extra.district,
          initialAddress: extra.address,
        );
      }
      return const LocationPickerScreen(readOnly: true);
    },
  ),
  GoRoute(
    path: RoutePaths.reviewCreate,
    name: 'review-create',
    builder: (context, state) {
      final (
        String jobId,
        String customerId,
        String providerId,
        String providerName,
      ) = state.extra as (String, String, String, String);
      return ReviewCreateScreen(
        jobId: jobId,
        customerId: customerId,
        providerId: providerId,
        providerName: providerName,
      );
    },
  ),
];
