import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/errors/repository_exception.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/offer_repository.dart';
import '../../domain/offer.dart';

import 'offer_providers.dart';

class OfferCreateState {
  const OfferCreateState({this.isSubmitting = false, this.failure});

  final bool isSubmitting;
  final RepositoryException? failure;

  OfferCreateState copyWith({
    bool? isSubmitting,
    RepositoryException? failure,
    bool clearFailure = false,
  }) {
    return OfferCreateState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}

class OfferCreateController extends StateNotifier<OfferCreateState> {
  OfferCreateController({required OfferRepository offerRepository})
    : _offerRepository = offerRepository,
      super(const OfferCreateState());

  final OfferRepository _offerRepository;

  Future<Offer?> submitOffer({
    required String jobId,
    required String providerId,
    required double price,
    String? description,
    String? estimatedDuration,
  }) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);

    try {
      final offer = await _offerRepository.createOfferForJob(
        jobId: jobId,
        providerId: providerId,
        price: price,
        description: description?.trim().isEmpty ?? true
            ? null
            : description!.trim(),
        estimatedDuration: estimatedDuration?.trim().isEmpty ?? true
            ? null
            : estimatedDuration!.trim(),
      );

      state = state.copyWith(isSubmitting: false);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixOffers);
      return offer;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        failure: repositoryExceptionFromObject(e),
      );
      return null;
    }
  }

  void clearFailure() {
    state = state.copyWith(clearFailure: true);
  }
}

final offerCreateControllerProvider =
    StateNotifierProvider.autoDispose<OfferCreateController, OfferCreateState>((
      ref,
    ) {
      return OfferCreateController(
        offerRepository: ref.watch(offerRepositoryProvider),
      );
    });
