import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/supabase_provider.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/domain/provider_verification_status.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../data/emergency_repository.dart';

final emergencyRepositoryProvider = Provider<EmergencyRepository>((ref) {
  return EmergencyRepository(ref.watch(supabaseClientProvider));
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
