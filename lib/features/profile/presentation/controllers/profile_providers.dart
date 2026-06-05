import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../data/profile_repository.dart';
import '../../data/supabase_profile_repository.dart';
import '../../data/not_configured_profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (!SupabaseConfig.hasCredentials) {
    return const NotConfiguredProfileRepository();
  }
  return SupabaseProfileRepository(ref.watch(supabaseClientProvider));
});
