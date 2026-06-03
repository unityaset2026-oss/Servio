import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/offer.dart';
import '../domain/offer_status.dart';

class OfferRepository {
  const OfferRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<Offer> createOffer(Offer offer) async {
    final response = await _supabase
        .from('offers')
        .insert(offer.toJson())
        .select()
        .single();
    return Offer.fromJson(response);
  }

  Future<List<Offer>> getOffersForJob(String jobId) async {
    final response = await _supabase
        .from('offers')
        .select()
        .eq('job_id', jobId)
        .order('created_at', ascending: false);
    return response.map(Offer.fromJson).toList();
  }

  Future<List<Offer>> getProviderOffers(String providerId) async {
    final response = await _supabase
        .from('offers')
        .select()
        .eq('provider_id', providerId)
        .order('created_at', ascending: false);
    return response.map(Offer.fromJson).toList();
  }

  Future<Offer> updateOfferStatus(String offerId, OfferStatus status) async {
    final response = await _supabase
        .from('offers')
        .update({'status': status.value})
        .eq('id', offerId)
        .select()
        .single();
    return Offer.fromJson(response);
  }
}
