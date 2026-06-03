import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/supabase_provider.dart';
import '../../data/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.watch(supabaseClientProvider));
});
