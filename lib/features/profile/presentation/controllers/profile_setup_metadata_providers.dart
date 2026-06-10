import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../data/profile_setup_metadata_repository.dart';
import '../../domain/profile_setup_metadata.dart';

final profileSetupMetadataRepositoryProvider =
    Provider<ProfileSetupMetadataRepository>((ref) {
      return ProfileSetupMetadataRepository(ref.watch(supabaseClientProvider));
    });

final activeServiceCitiesProvider = FutureProvider<List<ServiceCity>>((
  ref,
) async {
  if (!SupabaseConfig.hasCredentials) return const <ServiceCity>[];
  return ref.watch(profileSetupMetadataRepositoryProvider).getCities();
});

final activeServiceRegionsProvider = FutureProvider<List<ServiceRegion>>((
  ref,
) async {
  if (!SupabaseConfig.hasCredentials) return const <ServiceRegion>[];
  return ref.watch(profileSetupMetadataRepositoryProvider).getServiceRegions();
});

final activeProviderDocumentTypesProvider =
    FutureProvider<List<ProviderDocumentType>>((ref) async {
      if (!SupabaseConfig.hasCredentials) return const <ProviderDocumentType>[];
      return ref
          .watch(profileSetupMetadataRepositoryProvider)
          .getProviderDocumentTypes();
    });
