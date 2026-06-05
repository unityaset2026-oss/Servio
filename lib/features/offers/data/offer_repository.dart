import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/offer.dart';
import '../domain/offer_status.dart';

class OfferRepository {
  const OfferRepository(this._supabase);

  static const _offerColumns =
      'id, job_id, provider_id, price, description, estimated_duration, '
      'status, created_at, updated_at';

  final SupabaseClient _supabase;

  Future<Offer> createOffer(Offer offer) async {
    return SupabaseErrorMapper.guard('OfferRepository.createOffer', () async {
      final response = await _supabase
          .from('offers')
          .insert(offer.toJson())
          .select(_offerColumns)
          .single();
      return Offer.fromJson(response);
    });
  }

  Future<List<Offer>> getOffersForJob(
    String jobId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'OfferRepository.getOffersForJob',
      () async {
        final response = await _supabase
            .from('offers')
            .select(_offerColumns)
            .eq('job_id', jobId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(Offer.fromJson).toList();
      },
    );
  }

  Future<List<Offer>> getProviderOffers(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'OfferRepository.getProviderOffers',
      () async {
        final response = await _supabase
            .from('offers')
            .select(_offerColumns)
            .eq('provider_id', providerId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(Offer.fromJson).toList();
      },
    );
  }

  Future<Offer> updateOfferStatus(String offerId, OfferStatus status) async {
    return SupabaseErrorMapper.guard(
      'OfferRepository.updateOfferStatus',
      () async {
        final response = await _supabase
            .from('offers')
            .update({'status': status.value})
            .eq('id', offerId)
            .select(_offerColumns)
            .single();
        return Offer.fromJson(response);
      },
    );
  }
}
