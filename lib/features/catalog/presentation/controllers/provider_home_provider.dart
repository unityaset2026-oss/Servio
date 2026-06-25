import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/page_request.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../jobs/domain/job.dart';
import '../../../jobs/presentation/controllers/job_providers.dart';
import '../../../offers/domain/offer.dart';
import '../../../offers/presentation/controllers/offer_providers.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';

class ProviderHomeData {
  const ProviderHomeData({
    this.activeJobs = const [],
    this.availableJobs = const [],
    this.recentOffers = const [],
    this.activeJobCount = 0,
    this.availableJobCount = 0,
    this.avgRating = 0,
    this.totalReviews = 0,
  });

  final List<Job> activeJobs;
  final List<Job> availableJobs;
  final List<Offer> recentOffers;
  final int activeJobCount;
  final int availableJobCount;
  final double avgRating;
  final int totalReviews;
}

final providerHomeDataProvider =
    FutureProvider.autoDispose<ProviderHomeData>((ref) async {
  final auth = ref.watch(authControllerProvider);
  final uid = auth.session?.user.id;
  if (uid == null) return const ProviderHomeData();

  final profileView = await ref.watch(profileViewProvider(uid).future);
  final providerProfile = profileView.providerProfile;
  if (providerProfile == null) return const ProviderHomeData();

  final jobRepo = ref.watch(jobRepositoryProvider);
  final offerRepo = ref.watch(offerRepositoryProvider);

  final activeJobsFuture = jobRepo.getProviderActiveJobs(
    providerProfile.id,
    page: const PageRequest(pageSize: 3),
  );

  final availableJobsFuture = jobRepo.getAvailableJobs(
    categoryId: providerProfile.categoryId,
    city: profileView.profile?.city,
    districts: providerProfile.workingDistricts.isNotEmpty
        ? providerProfile.workingDistricts
        : null,
    page: const PageRequest(pageSize: 3),
  );

  final recentOffersFuture = offerRepo.getProviderOffers(
    providerProfile.id,
    page: const PageRequest(pageSize: 2),
  );

  final results = await Future.wait([
    activeJobsFuture,
    availableJobsFuture,
    recentOffersFuture,
  ]);

  final activeJobs = results[0] as List<Job>;
  final availableJobs = results[1] as List<Job>;
  final recentOffers = results[2] as List<Offer>;

  return ProviderHomeData(
    activeJobs: activeJobs,
    availableJobs: availableJobs,
    recentOffers: recentOffers,
    activeJobCount: activeJobs.length,
    availableJobCount: availableJobs.length,
    avgRating: providerProfile.avgRating,
    totalReviews: providerProfile.totalReviews,
  );
});
