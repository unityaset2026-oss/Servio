import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/auth_state.dart';

final authStateProvider = StateProvider<AuthState>((ref) {
  return const AuthState.guest();
});
