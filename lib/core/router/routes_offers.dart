import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../../features/jobs/domain/job.dart';
import '../../features/offers/domain/offer.dart';
import '../../features/offers/presentation/screens/offer_create_screen.dart';
import '../../features/offers/presentation/screens/my_offers_screen.dart';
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
    path: RoutePaths.myOffers,
    name: 'my-offers',
    builder: (context, state) => const MyOffersScreen(),
  ),
  GoRoute(
    path: RoutePaths.offerDetail,
    name: 'offer-detail',
    builder: (context, state) {
      final offer = state.extra as Offer;
      return OfferDetailScreen(offer: offer);
    },
  ),
];
