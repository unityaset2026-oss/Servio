import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/supabase_provider.dart';
import '../../data/emergency_repository.dart';

final emergencyRepositoryProvider = Provider<EmergencyRepository>((ref) {
  return EmergencyRepository(ref.watch(supabaseClientProvider));
});
