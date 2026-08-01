import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../notifications/data/notification_repository.dart';
import '../domain/offer.dart';
import '../domain/offer_status.dart';

class OfferRepository {
  const OfferRepository(this._supabase, this._notificationRepo);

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

  static const _offerWithProviderColumns =
      'id, job_id, provider_id, price, description, estimated_duration, '
      'status, created_at, updated_at, '
      'provider_profiles!offers_provider_id_fkey('
      'id, title, avg_rating, total_reviews, '
      'profile:profiles!provider_profiles_profile_id_fkey('
      'full_name, avatar_url, city, district, phone'
      '))';

  final SupabaseClient _supabase;
  final NotificationRepository _notificationRepo;

  Future<Offer> createOfferForJob({
    required String jobId,
    required String providerId,
    required double price,
    String? description,
    String? estimatedDuration,
  }) async {
    final created = await SupabaseErrorMapper.guard(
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

    _dispatchOfferCreatedIfNeeded(created, providerId);

    return created;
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
            .order('created_at', ascending: false)
            .limit(1)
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
            .select(_offerWithProviderColumns)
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
    final accepted = await SupabaseErrorMapper.guard(
      'OfferRepository.acceptOffer',
      () async {
        final response = await _supabase.rpc(
          'accept_offer',
          params: {'p_offer_id': offerId},
        );
        return Offer.fromJson(response);
      },
    );

    _dispatchOfferAccepted(accepted);

    return accepted;
  }

  Future<Offer?> getOfferById(String offerId) async {
    return SupabaseErrorMapper.guard('OfferRepository.getOfferById', () async {
      final response = await _supabase
          .from('offers')
          .select(_offerColumns)
          .eq('id', offerId)
          .maybeSingle();
      return response != null ? Offer.fromJson(response) : null;
    });
  }

  Future<Offer?> getAcceptedOfferForJob(String jobId) async {
    return SupabaseErrorMapper.guard(
      'OfferRepository.getAcceptedOfferForJob',
      () async {
        final response = await _supabase
            .from('offers')
            .select(_offerColumns)
            .eq('job_id', jobId)
            .eq('status', 'accepted')
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();
        return response != null ? Offer.fromJson(response) : null;
      },
    );
  }

  // ── Notification dispatch helpers ────────────────────────────────────────

  /// Fetches the job to find its customer, then dispatches an `offer_created`
  /// notification. Fire-and-forget — failures are silently ignored.
  Future<void> _dispatchOfferCreatedIfNeeded(
    Offer offer,
    String providerProfileId,
  ) async {
    try {
      final customerId = await _fetchJobCustomerId(offer.jobId);
      if (customerId == null) return;
      await _notificationRepo.dispatchNotification(
        recipientProfileId: customerId,
        title: 'Yeni Teklif',
        body: 'Talebiniz için yeni bir teklif aldınız.',
        data: {
          'type': 'offer_created',
          'offer_id': offer.id,
          'job_id': offer.jobId,
          'provider_id': providerProfileId,
        },
      );
    } catch (_) {
      // Fire-and-forget — do not block main flow
    }
  }

  /// Dispatches an `offer_accepted` notification to the provider.
  /// Fire-and-forget — failures are silently ignored.
  Future<void> _dispatchOfferAccepted(Offer offer) async {
    try {
      final profileId = await fetchProviderProfileId(offer.providerId);
      if (profileId == null) return;
      await _notificationRepo.dispatchNotification(
        recipientProfileId: profileId,
        title: 'Teklif Kabul Edildi',
        body: 'Teklifiniz müşteri tarafından kabul edildi.',
        data: {
          'type': 'offer_accepted',
          'offer_id': offer.id,
          'job_id': offer.jobId,
        },
      );
    } catch (_) {
      // Fire-and-forget — do not block main flow
    }
  }

  @visibleForTesting
  Future<String?> fetchProviderProfileId(String providerProfileId) async {
    try {
      final response = await _supabase.rpc(
        'get_profile_id_for_provider',
        params: {'p_provider_id': providerProfileId},
      );
      return response as String?;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _fetchJobCustomerId(String jobId) async {
    try {
      final response = await _supabase
          .from('jobs')
          .select('customer_id')
          .eq('id', jobId)
          .single();
      return response['customer_id'] as String?;
    } catch (_) {
      return null;
    }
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
    final providerProfiles = normalized['provider_profiles'];
    if (providerProfiles is Map<String, dynamic>) {
      final pp = providerProfiles;
      final profile = pp['profile'];
      normalized['provider_info'] = {
        'provider_id': normalized['provider_id'],
        'provider_title': pp['title'],
        'provider_avg_rating': pp['avg_rating'],
        'provider_total_reviews': pp['total_reviews'],
        if (profile is Map<String, dynamic>) ...{
          'provider_full_name': profile['full_name'],
          'provider_avatar_url': profile['avatar_url'],
          'provider_city': profile['city'],
          'provider_district': profile['district'],
          'provider_phone': profile['phone'],
        },
      };
    }
    normalized.remove('provider_profiles');
    return Offer.fromJson(normalized);
  }
}
