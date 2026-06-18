import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../../features/catalog/presentation/screens/customer_home_screen.dart';
import '../../features/catalog/presentation/screens/provider_home_screen.dart';
import '../../features/chat/domain/conversation.dart';
import '../../features/chat/presentation/screens/conversations_screen.dart';
import '../../features/chat/presentation/screens/chat_detail_screen.dart';
import '../../features/reviews/presentation/screens/review_create_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';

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
      final conversation = state.extra as Conversation;
      return ChatDetailScreen(conversation: conversation);
    },
  ),
  GoRoute(
    path: RoutePaths.reviewCreate,
    name: 'review-create',
    builder: (context, state) {
      final (String jobId, String customerId, String providerId, String providerName) =
          state.extra as (String, String, String, String);
      return ReviewCreateScreen(
        jobId: jobId,
        customerId: customerId,
        providerId: providerId,
        providerName: providerName,
      );
    },
  ),
];
