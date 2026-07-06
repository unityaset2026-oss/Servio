import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../localization/l10n_extensions.dart';
import '../../features/chat/domain/conversation_summary.dart';
import '../../features/reviews/domain/review_create_args.dart';
import '../../features/chat/presentation/screens/chat_detail_screen.dart';
import '../../features/reviews/presentation/screens/review_create_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../shared/domain/location_view_extra.dart';
import '../../shared/widgets/location_picker_screen.dart';

final List<GoRoute> miscRoutes = [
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
        return Scaffold(body: Center(child: Text(context.l10n.chatNotFound)));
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
      final extra = state.extra;
      if (extra is! ReviewCreateArgs) {
        return Scaffold(body: Center(child: Text(context.l10n.reviewNotFound)));
      }
      return ReviewCreateScreen(
        jobId: extra.jobId,
        reviewerId: extra.reviewerId,
        revieweeId: extra.revieweeId,
        targetType: extra.targetType,
        revieweeName: extra.revieweeName,
        providerId: extra.providerId,
        appointmentId: extra.appointmentId,
      );
    },
  ),
];
