import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/errors/repository_exception.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/offer_repository.dart';
import '../../domain/offer_status.dart';
import 'offer_providers.dart';

class OfferActionState {
  const OfferActionState({
    this.activeOfferId,
    this.isAccepting = false,
    this.isRejecting = false,
    this.isCancelling = false,
    this.failure,
  });

  final String? activeOfferId;
  final bool isAccepting;
  final bool isRejecting;
  final bool isCancelling;
  final RepositoryException? failure;

  OfferActionState copyWith({
    String? activeOfferId,
    bool? isAccepting,
    bool? isRejecting,
    bool? isCancelling,
    RepositoryException? failure,
    bool clearActiveOfferId = false,
    bool clearFailure = false,
  }) {
    return OfferActionState(
      activeOfferId: clearActiveOfferId
          ? null
          : activeOfferId ?? this.activeOfferId,
      isAccepting: isAccepting ?? this.isAccepting,
      isRejecting: isRejecting ?? this.isRejecting,
      isCancelling: isCancelling ?? this.isCancelling,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}

class OfferActionController extends StateNotifier<OfferActionState> {
  OfferActionController({required OfferRepository offerRepository})
    : _offerRepository = offerRepository,
      super(const OfferActionState());

  final OfferRepository _offerRepository;

  Future<bool> acceptOffer(String offerId) async {
    state = state.copyWith(
      activeOfferId: offerId,
      isAccepting: true,
      clearFailure: true,
    );

    try {
      await _offerRepository.acceptOffer(offerId);
      state = state.copyWith(isAccepting: false, clearActiveOfferId: true);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixOffers);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixJobs);
      return true;
    } catch (e) {
      state = state.copyWith(
        isAccepting: false,
        failure: repositoryExceptionFromObject(e),
      );
      return false;
    }
  }

  Future<bool> rejectOffer(String offerId) async {
    state = state.copyWith(
      activeOfferId: offerId,
      isRejecting: true,
      clearFailure: true,
    );

    try {
      await _offerRepository.updateOfferStatus(offerId, OfferStatus.rejected);
      state = state.copyWith(isRejecting: false, clearActiveOfferId: true);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixOffers);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixJobs);
      return true;
    } catch (e) {
      state = state.copyWith(
        isRejecting: false,
        failure: repositoryExceptionFromObject(e),
      );
      return false;
    }
  }

  Future<bool> cancelOffer(String offerId) async {
    state = state.copyWith(
      activeOfferId: offerId,
      isCancelling: true,
      clearFailure: true,
    );

    try {
      await _offerRepository.updateOfferStatus(offerId, OfferStatus.cancelled);
      state = state.copyWith(isCancelling: false, clearActiveOfferId: true);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixOffers);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixJobs);
      return true;
    } catch (e) {
      state = state.copyWith(
        isCancelling: false,
        failure: repositoryExceptionFromObject(e),
      );
      return false;
    }
  }

  void clearFailure() {
    state = state.copyWith(clearFailure: true);
  }
}

final offerActionControllerProvider =
    StateNotifierProvider.autoDispose<OfferActionController, OfferActionState>((
      ref,
    ) {
      return OfferActionController(
        offerRepository: ref.watch(offerRepositoryProvider),
      );
    });
