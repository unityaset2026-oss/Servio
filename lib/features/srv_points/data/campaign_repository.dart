import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/campaign.dart';
import '../domain/campaign_status.dart';

String _todayDate() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}

class CampaignRepository {
  const CampaignRepository(this._supabase);

  static const _campaignColumns =
      'id, provider_id, title, description, discount_rate, category_id, '
      'city, districts, image_url, terms, start_date, end_date, status, '
      'is_boosted, boost_start, boost_end, created_at, updated_at';

  static const _campaignWithProviderColumns =
      'id, provider_id, title, description, discount_rate, category_id, '
      'city, districts, image_url, terms, start_date, end_date, status, '
      'is_boosted, boost_start, boost_end, created_at, updated_at, '
      'provider_profiles!campaigns_provider_id_fkey('
      'id, title, avg_rating, total_reviews, '
      'profile:profiles!provider_profiles_profile_id_fkey(full_name, avatar_url)'
      ')';

  final SupabaseClient _supabase;

  // ── Provider Operations ───────────────────────────────────────────────────

  Future<Campaign> createCampaign({
    required String title,
    String? description,
    double discountRate = 10.00,
    String? categoryId,
    String? city,
    List<String>? districts,
    String? imageUrl,
    String? terms,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return SupabaseErrorMapper.guard(
      'CampaignRepository.createCampaign',
      () async {
        final response = await _supabase.rpc(
          'create_campaign',
          params: {
            'p_title': title,
            'p_description': description,
            'p_discount_rate': discountRate,
            'p_category_id': categoryId,
            'p_city': city,
            'p_districts': districts,
            'p_image_url': imageUrl,
            'p_terms': terms,
            'p_start_date': startDate.toIso8601String().substring(0, 10),
            'p_end_date': endDate.toIso8601String().substring(0, 10),
          },
        );
        final campaignId = (response as Map<String, dynamic>)['campaign_id'];
        final created = await getCampaign(campaignId);
        return created!;
      },
    );
  }

  Future<Campaign> updateCampaignMetadata({
    required String campaignId,
    String? title,
    String? description,
    double? discountRate,
    String? categoryId,
    String? city,
    List<String>? districts,
    String? imageUrl,
    String? terms,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return SupabaseErrorMapper.guard(
      'CampaignRepository.updateCampaignMetadata',
      () async {
        final params = <String, dynamic>{'p_campaign_id': campaignId};
        if (title != null) params['p_title'] = title;
        if (description != null) params['p_description'] = description;
        if (discountRate != null) params['p_discount_rate'] = discountRate;
        if (categoryId != null) params['p_category_id'] = categoryId;
        if (city != null) params['p_city'] = city;
        if (districts != null) params['p_districts'] = districts;
        if (imageUrl != null) params['p_image_url'] = imageUrl;
        if (terms != null) params['p_terms'] = terms;
        if (startDate != null) {
          params['p_start_date'] = startDate.toIso8601String().substring(0, 10);
        }
        if (endDate != null) {
          params['p_end_date'] = endDate.toIso8601String().substring(0, 10);
        }

        await _supabase.rpc('update_campaign', params: params);
        return (await getCampaign(campaignId))!;
      },
    );
  }

  Future<Campaign> pauseCampaign(String campaignId) async {
    return SupabaseErrorMapper.guard(
      'CampaignRepository.pauseCampaign',
      () async {
        await _supabase.rpc(
          'pause_campaign',
          params: {'p_campaign_id': campaignId},
        );
        return (await getCampaign(campaignId))!;
      },
    );
  }

  Future<Map<String, dynamic>> boostCampaign({
    required String campaignId,
    int days = 1,
  }) async {
    return SupabaseErrorMapper.guard(
      'CampaignRepository.boostCampaign',
      () async {
        final response = await _supabase.rpc(
          'boost_campaign_with_srv',
          params: {'p_campaign_id': campaignId, 'p_days': days},
        );
        return Map<String, dynamic>.from(response);
      },
    );
  }

  // ── Provider Reads ────────────────────────────────────────────────────────

  Future<List<Campaign>> getProviderCampaigns(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'CampaignRepository.getProviderCampaigns',
      () async {
        final response = await _supabase
            .from('campaigns')
            .select(_campaignColumns)
            .eq('provider_id', providerId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(_campaignFromJson).toList();
      },
    );
  }

  // ── Public Reads ──────────────────────────────────────────────────────────

  Future<List<Campaign>> getActiveCampaigns({
    String? categoryId,
    String? city,
    List<String>? districts,
    bool boostedOnly = false,
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'CampaignRepository.getActiveCampaigns',
      () async {
        var query = _supabase
            .from('campaigns')
            .select(_campaignWithProviderColumns)
            .eq('status', 'active')
            .lte('start_date', _todayDate())
            .gte('end_date', _todayDate());

        if (categoryId != null) {
          query = query.eq('category_id', categoryId);
        }
        if (city != null) {
          query = query.eq('city', city);
        }
        if (districts != null && districts.isNotEmpty) {
          query = query.overlaps('districts', districts);
        }
        if (boostedOnly) {
          query = query
              .eq('is_boosted', true)
              .gt('boost_end', DateTime.now().toUtc().toIso8601String());
        }

        final response = await query
            .order('is_boosted', ascending: false)
            .order('created_at', ascending: false)
            .range(page.from, page.to);

        return response.map(_campaignFromJson).toList();
      },
    );
  }

  Future<Campaign?> getCampaign(String campaignId) async {
    return SupabaseErrorMapper.guard(
      'CampaignRepository.getCampaign',
      () async {
        final response = await _supabase
            .from('campaigns')
            .select(_campaignWithProviderColumns)
            .eq('id', campaignId)
            .maybeSingle();
        return response == null ? null : _campaignFromJson(response);
      },
    );
  }

  // ── Admin Operations ──────────────────────────────────────────────────────

  Future<Campaign> _adminDirectUpdate(
    String campaignId,
    Map<String, dynamic> updates,
  ) async {
    return SupabaseErrorMapper.guard(
      'CampaignRepository._adminDirectUpdate',
      () async {
        final response = await _supabase
            .from('campaigns')
            .update(updates)
            .eq('id', campaignId)
            .select(_campaignColumns)
            .single();
        return Campaign.fromJson(response);
      },
    );
  }

  Future<Campaign> adminRemoveCampaign(String campaignId) {
    return _adminDirectUpdate(campaignId, {
      'status': CampaignStatus.removed.value,
    });
  }

  Future<Campaign> adminUpdateCampaignStatus(
    String campaignId,
    CampaignStatus status,
  ) {
    return _adminDirectUpdate(campaignId, {'status': status.value});
  }

  Future<List<Campaign>> getAllCampaigns({
    CampaignStatus? statusFilter,
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'CampaignRepository.getAllCampaigns',
      () async {
        var query = _supabase
            .from('campaigns')
            .select(_campaignWithProviderColumns);

        if (statusFilter != null) {
          query = query.eq('status', statusFilter.value);
        }

        final response = await query
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(_campaignFromJson).toList();
      },
    );
  }

  Campaign _campaignFromJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);
    final boostEndValue = normalized['boost_end'];
    final boostEnd = boostEndValue is String
        ? DateTime.tryParse(boostEndValue)
        : boostEndValue is DateTime
        ? boostEndValue
        : null;
    if (boostEnd == null || !boostEnd.isAfter(DateTime.now().toUtc())) {
      normalized['is_boosted'] = false;
    }
    final pp = normalized['provider_profiles'];
    if (pp is Map<String, dynamic>) {
      final profile = pp['profile'];
      normalized['provider_info'] = {
        'provider_id': normalized['provider_id'],
        'provider_title': pp['title'],
        'provider_avg_rating': pp['avg_rating'],
        'provider_total_reviews': pp['total_reviews'],
        if (profile is Map<String, dynamic>) ...{
          'provider_full_name': profile['full_name'],
          'provider_avatar_url': profile['avatar_url'],
        },
      };
    }
    normalized.remove('provider_profiles');
    return Campaign.fromJson(normalized);
  }
}
