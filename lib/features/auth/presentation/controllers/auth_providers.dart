import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../data/auth_repository.dart';
import '../../data/not_configured_auth_repository.dart';
import '../../data/supabase_auth_repository.dart';
import 'auth_controller.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (!SupabaseConfig.hasCredentials) {
    return const NotConfiguredAuthRepository();
  }
  return SupabaseAuthRepository(ref.watch(supabaseClientProvider));
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthControllerState>((ref) {
      return AuthController(ref.watch(authRepositoryProvider));
    });

final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authControllerProvider).session?.user.id;
});
