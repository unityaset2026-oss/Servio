import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../../features/srv_points/presentation/screens/service_completion_confirm_screen.dart';
import '../../features/srv_points/presentation/screens/srv_wallet_screen.dart';
import '../../features/srv_points/presentation/screens/srv_transactions_screen.dart';
import '../../features/srv_points/presentation/screens/srv_loyalty_screen.dart';
import '../../features/srv_points/presentation/screens/srv_loyalty_detail_screen.dart';
import '../../features/srv_points/presentation/screens/srv_discount_request_screen.dart';
import '../../features/srv_points/presentation/screens/provider_promotion_screen.dart';
import '../../features/srv_points/presentation/screens/provider_promotion_history_screen.dart';
import '../../features/srv_points/presentation/screens/campaigns_screen.dart';
import '../../features/srv_points/presentation/screens/campaign_detail_screen.dart';
import '../../features/srv_points/presentation/screens/provider_campaign_create_screen.dart';
import '../../features/srv_points/presentation/screens/provider_campaign_edit_screen.dart';
import '../../features/srv_points/presentation/screens/provider_campaigns_screen.dart';
import '../../features/srv_points/presentation/screens/provider_srv_discount_requests_screen.dart';

final List<GoRoute> srvPointsRoutes = [
  // ── Service Completion & SRV Earning (Faz 2) ──────────────────────────
  GoRoute(
    path: '/jobs/:jobId/confirm-completion',
    name: 'service-completion-confirm',
    builder: (context, state) {
      final jobId = state.pathParameters['jobId']!;
      final extra = state.extra;
      final appointmentId =
          extra is String ? extra : state.uri.queryParameters['appointmentId'];
      return ServiceCompletionConfirmScreen(
        jobId: jobId,
        appointmentId: appointmentId ?? '',
      );
    },
  ),

  // ── Wallet & Profile (Faz 3) ──────────────────────────────────────────
  GoRoute(
    path: RoutePaths.srvWallet,
    name: 'srv-wallet',
    builder: (context, state) => const SrvWalletScreen(),
  ),
  GoRoute(
    path: RoutePaths.srvTransactions,
    name: 'srv-transactions',
    builder: (context, state) => const SrvTransactionsScreen(),
  ),
  GoRoute(
    path: RoutePaths.srvLoyalty,
    name: 'srv-loyalty',
    builder: (context, state) => const SrvLoyaltyScreen(),
  ),

  // ── Discount Request & Transfer (Faz 4) ───────────────────────────────
  GoRoute(
    path: RoutePaths.srvDiscount,
    name: 'srv-discount',
    builder: (context, state) => const SrvDiscountRequestScreen(),
  ),

  // ── Loyalty Detail (Faz 5) ────────────────────────────────────────────
  GoRoute(
    path: RoutePaths.srvLoyaltyDetail,
    name: 'srv-loyalty-detail',
    builder: (context, state) => const SrvLoyaltyDetailScreen(),
  ),

  // ── Provider Promotion (Faz 6) ────────────────────────────────────────
  GoRoute(
    path: RoutePaths.providerPromotionNew,
    name: 'provider-promotion-new',
    builder: (context, state) => const ProviderPromotionScreen(),
  ),
  GoRoute(
    path: RoutePaths.providerPromotions,
    name: 'provider-promotions',
    builder: (context, state) => const ProviderPromotionHistoryScreen(),
  ),

  // ── Campaigns (Faz 7) ─────────────────────────────────────────────────
  GoRoute(
    path: RoutePaths.campaigns,
    name: 'campaigns',
    builder: (context, state) => const CampaignsScreen(),
  ),
  GoRoute(
    path: RoutePaths.campaignDetail,
    name: 'campaign-detail',
    builder: (context, state) => const CampaignDetailScreen(),
  ),
  GoRoute(
    path: RoutePaths.providerCampaignCreate,
    name: 'provider-campaign-create',
    builder: (context, state) => const ProviderCampaignCreateScreen(),
  ),
  GoRoute(
    path: RoutePaths.providerCampaigns,
    name: 'provider-campaigns',
    builder: (context, state) => const ProviderCampaignsScreen(),
  ),
  GoRoute(
    path: RoutePaths.providerCampaignEdit,
    name: 'provider-campaign-edit',
    builder: (context, state) {
      final campaignId = state.pathParameters['campaignId']!;
      return ProviderCampaignEditScreen(campaignId: campaignId);
    },
  ),
  GoRoute(
    path: RoutePaths.providerSrvDiscountRequests,
    name: 'provider-srv-discount-requests',
    builder: (context, state) => const ProviderSrvDiscountRequestsScreen(),
  ),
];
