import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/profile.dart';
import '../domain/provider_profile.dart';

class ProfileRepository {
  const ProfileRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<Profile> createProfile(Profile profile) async {
    final response = await _supabase
        .from('profiles')
        .insert(profile.toJson())
        .select()
        .single();
    return Profile.fromJson(response);
  }

  Future<Profile?> getProfile(String userId) async {
    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    return response == null ? null : Profile.fromJson(response);
  }

  Future<Profile> updateProfile(
    String userId,
    Map<String, dynamic> updates,
  ) async {
    final response = await _supabase
        .from('profiles')
        .update(updates)
        .eq('id', userId)
        .select()
        .single();
    return Profile.fromJson(response);
  }

  Future<ProviderProfile> createProviderProfile(ProviderProfile profile) async {
    final response = await _supabase
        .from('provider_profiles')
        .insert(profile.toJson())
        .select()
        .single();
    return ProviderProfile.fromJson(response);
  }

  Future<ProviderProfile?> getProviderProfile(String providerId) async {
    final response = await _supabase
        .from('provider_profiles')
        .select()
        .eq('id', providerId)
        .maybeSingle();
    return response == null ? null : ProviderProfile.fromJson(response);
  }

  Future<ProviderProfile?> getProviderProfileByUserId(String userId) async {
    final response = await _supabase
        .from('provider_profiles')
        .select()
        .eq('profile_id', userId)
        .maybeSingle();
    return response == null ? null : ProviderProfile.fromJson(response);
  }

  Future<ProviderProfile> updateProviderProfile(
    String providerId,
    Map<String, dynamic> updates,
  ) async {
    final response = await _supabase
        .from('provider_profiles')
        .update(updates)
        .eq('id', providerId)
        .select()
        .single();
    return ProviderProfile.fromJson(response);
  }
}
