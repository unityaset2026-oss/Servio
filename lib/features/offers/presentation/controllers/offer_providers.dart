import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/page_request.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/offer_repository.dart';
import '../../domain/offer.dart';
import '../../domain/offer_status.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../notifications/presentation/controllers/notification_providers.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';

final offerRepositoryProvider = Provider<OfferRepository>((ref) {
  return OfferRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(notificationRepositoryProvider),
  );
});

final offerByIdProvider = FutureProvider.autoDispose.family<Offer?, String>(
  (ref, offerId) async {
    return ref.watch(offerRepositoryProvider).getOfferById(offerId);
  },
);

final providerOfferForJobProvider = FutureProvider.autoDispose
    .family<Offer?, String>((ref, jobId) {
      final currentUserId = ref.watch(authControllerProvider).session?.user.id;
      if (currentUserId == null) return null;

      final profileView = ref
          .watch(profileViewProvider(currentUserId))
          .valueOrNull;
      final providerProfile = profileView?.providerProfile;

      if (providerProfile == null) return null;

      return ref
          .watch(offerRepositoryProvider)
          .getProviderOfferForJob(jobId: jobId, providerId: providerProfile.id);
    });

final offerControllerProvider =
    StateNotifierProvider<OfferController, AsyncControllerState<List<Offer>>>((
      ref,
    ) {
      return OfferController(ref.watch(offerRepositoryProvider));
    });

class OfferController extends StateNotifier<AsyncControllerState<List<Offer>>> {
  OfferController(this._repository) : super(const AsyncControllerState());

  final OfferRepository _repository;

  Future<void> loadOffersForJob(
    String jobId, {
    PageRequest page = const PageRequest(),
  }) {
    return _load(() => _repository.getOffersForJob(jobId, page: page));
  }

  Future<void> loadProviderOffers(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) {
    return _load(() => _repository.getProviderOffers(providerId, page: page));
  }

  Future<Offer?> updateOfferStatus(String offerId, OfferStatus status) {
    return _mutate(() => _repository.updateOfferStatus(offerId, status));
  }

  Future<void> _load(Future<List<Offer>> Function() operation) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final offers = await operation();
      state = state.copyWith(isLoading: false, data: offers);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
    }
  }

  Future<Offer?> _mutate(
    Future<Offer> Function() operation, {
    bool append = false,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final offer = await operation();
      final current = state.data ?? const <Offer>[];
      final next = append
          ? [offer, ...current]
          : current.map((item) => item.id == offer.id ? offer : item).toList();
      state = state.copyWith(isLoading: false, data: next);
      return offer;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
      return null;
    }
  }
}
