import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../../features/jobs/domain/job.dart';
import '../../features/jobs/presentation/screens/job_create_screen.dart';
import '../../features/jobs/presentation/screens/my_jobs_screen.dart';
import '../../features/jobs/presentation/screens/job_detail_screen.dart';
import '../../features/jobs/presentation/screens/provider_available_jobs_screen.dart';
import '../../features/catalog/presentation/screens/provider_search_screen.dart';
import '../../features/favorites/presentation/screens/favorite_providers_screen.dart';

final List<GoRoute> jobRoutes = [
  GoRoute(
    path: RoutePaths.jobCreate,
    name: 'job-create',
    builder: (context, state) => const JobCreateScreen(),
  ),
  GoRoute(
    path: RoutePaths.myJobs,
    name: 'my-jobs',
    builder: (context, state) => const MyJobsScreen(),
  ),
  GoRoute(
    path: RoutePaths.jobDetail,
    name: 'job-detail',
    builder: (context, state) {
      final job = state.extra as Job;
      return JobDetailScreen(job: job);
    },
  ),
  GoRoute(
    path: RoutePaths.providerJobs,
    name: 'provider-jobs',
    builder: (context, state) => const ProviderAvailableJobsScreen(),
  ),
  GoRoute(
    path: RoutePaths.providerSearch,
    name: 'provider-search',
    builder: (context, state) => const ProviderSearchScreen(),
  ),
  GoRoute(
    path: RoutePaths.favorites,
    name: 'favorites',
    builder: (context, state) => const FavoriteProvidersScreen(),
  ),
];
