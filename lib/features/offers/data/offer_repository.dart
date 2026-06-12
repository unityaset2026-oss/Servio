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

  static const _offerWithJobColumns =
      'id, job_id, provider_id, price, description, estimated_duration, '
      'status, created_at, updated_at, '
      'job:jobs(*, customer:profiles!jobs_customer_id_fkey('
      'id, phone, email, full_name, avatar_url, role, customer_type, address, '
      'preferred_category_ids, district, city, latitude, longitude, is_active, '
      'is_profile_completed, created_at, updated_at'
      '))';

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

  Future<Offer> createOfferFromMap(Map<String, dynamic> data) async {
    return SupabaseErrorMapper.guard(
      'OfferRepository.createOfferFromMap',
      () async {
        final response = await _supabase
            .from('offers')
            .insert(data)
            .select(_offerColumns)
            .single();
        return Offer.fromJson(response);
      },
    );
  }

  Future<Offer> createOfferForJob({
    required String jobId,
    required String providerId,
    required double price,
    String? description,
    String? estimatedDuration,
  }) async {
    return SupabaseErrorMapper.guard(
      'OfferRepository.createOfferForJob',
      () async {
        final response = await _supabase.rpc(
          'create_offer',
          params: {
            'p_job_id': jobId,
            'p_provider_id': providerId,
            'p_price': price,
            'p_description': description,
            'p_estimated_duration': estimatedDuration,
          },
        );
        return Offer.fromJson(response);
      },
    );
  }

  Future<Offer?> getProviderOfferForJob({
    required String jobId,
    required String providerId,
  }) async {
    return SupabaseErrorMapper.guard(
      'OfferRepository.getProviderOfferForJob',
      () async {
        final response = await _supabase
            .from('offers')
            .select(_offerColumns)
            .eq('job_id', jobId)
            .eq('provider_id', providerId)
            .maybeSingle();
        return response != null ? Offer.fromJson(response) : null;
      },
    );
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
        return response.map(_offerFromJson).toList();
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
            .select(_offerWithJobColumns)
            .eq('provider_id', providerId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(_offerFromJson).toList();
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

  Future<Offer> acceptOffer(String offerId) async {
    return SupabaseErrorMapper.guard('OfferRepository.acceptOffer', () async {
      final response = await _supabase.rpc(
        'accept_offer',
        params: {'p_offer_id': offerId},
      );
      return Offer.fromJson(response);
    });
  }

  Offer _offerFromJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);
    final job = normalized['job'];
    if (job is Map<String, dynamic>) {
      final normalizedJob = Map<String, dynamic>.from(job);
      final customer = normalizedJob.remove('customer');
      normalized['job'] = normalizedJob;
      if (customer is Map<String, dynamic>) {
        normalized['customer_profile'] = customer;
      }
    }
    return Offer.fromJson(normalized);
  }
}
