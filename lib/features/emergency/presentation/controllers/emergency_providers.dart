import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/supabase_provider.dart';
import '../../../../core/utils/distance.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/domain/provider_verification_status.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../data/emergency_repository.dart';

final emergencyRepositoryProvider = Provider<EmergencyRepository>((ref) {
  return EmergencyRepository(ref.watch(supabaseClientProvider));
});

class EmergencyJobViewModel {
  const EmergencyJobViewModel({
    required this.jobId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.district,
    required this.city,
    this.distanceKm,
    required this.createdAt,
    required this.providerProfileId,
  });

  final String jobId;
  final String title;
  final String description;
  final String categoryId;
  final String district;
  final String city;
  final double? distanceKm;
  final DateTime createdAt;
  final String providerProfileId;
}

final emergencyJobsProvider =
    FutureProvider.autoDispose<List<EmergencyJobViewModel>>((ref) async {
      final uid = ref.read(authControllerProvider).session?.user.id;
      if (uid == null) return [];

      final profileView = await ref.read(profileViewProvider(uid).future);
      final providerProfile = profileView.providerProfile;
      if (providerProfile == null) return [];
      if (!providerProfile.verificationStatus.isApproved) return [];
      if (!providerProfile.emergencyService) return [];

      final repository = ref.read(emergencyRepositoryProvider);
      final profile = profileView.profile;

      final jobs = await repository.getNearbyEmergencyJobs(
        providerId: providerProfile.id,
        categoryId: providerProfile.categoryId,
      );

      return jobs.map((job) {
        final distance = (job.latitude != null && job.longitude != null)
            ? haversineKm(
                lat1: profile?.latitude ?? 0,
                lon1: profile?.longitude ?? 0,
                lat2: job.latitude!,
                lon2: job.longitude!,
              )
            : null;

        return EmergencyJobViewModel(
          jobId: job.id,
          title: job.title,
          description: job.description ?? '',
          categoryId: job.categoryId,
          district: job.district ?? '',
          city: job.city ?? '',
          distanceKm: distance,
          createdAt: job.createdAt ?? DateTime.now(),
          providerProfileId: providerProfile.id,
        );
      }).toList();
    });

final emergencyJobCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final uid = ref.read(authControllerProvider).session?.user.id;
  if (uid == null) return 0;

  final profileView = await ref.read(profileViewProvider(uid).future);
  final provider = profileView.providerProfile;
  if (provider == null) return 0;
  if (!provider.verificationStatus.isApproved) return 0;
  if (!provider.emergencyService) return 0;

  final repository = ref.read(emergencyRepositoryProvider);

  final jobs = await repository.getNearbyEmergencyJobs(
    providerId: provider.id,
    categoryId: provider.categoryId,
  );

  return jobs.length;
});
