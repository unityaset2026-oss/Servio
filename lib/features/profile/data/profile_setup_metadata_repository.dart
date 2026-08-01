import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/profile_setup_metadata.dart';

class ProfileSetupMetadataRepository {
  const ProfileSetupMetadataRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<List<ServiceCity>> getCities() {
    return SupabaseErrorMapper.guard(
      'ProfileSetupMetadataRepository.getCities',
      () async {
        final response = await _supabase
            .from('cities')
            .select('id, name, slug, plate_code, sort_order')
            .eq('is_active', true)
            .order('sort_order', ascending: true);
        return response.map(ServiceCity.fromJson).toList();
      },
    );
  }

  Future<List<ServiceRegion>> getServiceRegions() {
    return SupabaseErrorMapper.guard(
      'ProfileSetupMetadataRepository.getServiceRegions',
      () async {
        final response = await _supabase
            .from('service_regions')
            .select(
              'id, city_id, district_id, sort_order, '
              'cities!inner(name), districts!inner(name)',
            )
            .eq('is_active', true)
            .order('sort_order', ascending: true);
        return response.map(ServiceRegion.fromJson).toList();
      },
    );
  }

  Future<List<ProviderDocumentType>> getProviderDocumentTypes() {
    return SupabaseErrorMapper.guard(
      'ProfileSetupMetadataRepository.getProviderDocumentTypes',
      () async {
        final response = await _supabase
            .from('provider_document_types')
            .select(
              'id, code, title, description, icon, is_required, sort_order',
            )
            .eq('is_active', true)
            .order('sort_order', ascending: true);
        return response.map(ProviderDocumentType.fromJson).toList();
      },
    );
  }
}
