import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../localization/l10n_extensions.dart';
import '../../features/jobs/domain/job.dart';
import '../../features/offers/domain/offer.dart';
import '../../features/offers/presentation/screens/offer_create_screen.dart';
import '../../features/offers/presentation/screens/offer_detail_screen.dart';

final List<GoRoute> offerRoutes = [
  GoRoute(
    path: RoutePaths.offerCreate,
    name: 'offer-create',
    builder: (context, state) {
      final job = state.extra as Job;
      return OfferCreateScreen(job: job);
    },
  ),
  GoRoute(
    path: RoutePaths.offerDetail,
    name: 'offer-detail',
    builder: (context, state) {
      final extra = state.extra;
      if (extra is Offer) {
        return OfferDetailScreen(offer: extra);
      }
      if (extra is String) {
        return OfferDetailScreen(offerId: extra);
      }
      return Scaffold(body: Center(child: Text(context.l10n.offerNotFound)));
    },
  ),
];
