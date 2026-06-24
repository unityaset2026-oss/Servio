import 'package:supabase_flutter/supabase_flutter.dart';

class TestSeed {
  const TestSeed._();

  static const categoryId = 'e2e00000-0000-0000-0000-000000000100';
  static const customerProfileId = 'e2e00000-0000-0000-0000-000000000001';
  static const providerProfileId = 'e2e00000-0000-0000-0000-000000000002';
  static const providerProfileProviderId = 'e2e00000-0000-0000-0000-000000000010';
  static const jobId = 'e2e00000-0000-0000-0000-000000000200';
  static const offerId = 'e2e00000-0000-0000-0000-000000000300';

  static Future<bool> verifySeedDataExists(SupabaseClient client) async {
    try {
      await client.from('categories').select('id').eq('id', categoryId).single();
    } catch (_) {
      return false;
    }
    try {
      await client.from('profiles').select('id').eq('id', customerProfileId).single();
    } catch (_) {
      return false;
    }
    try {
      await client.from('profiles').select('id').eq('id', providerProfileId).single();
    } catch (_) {
      return false;
    }
    try {
      await client.from('provider_profiles').select('id').eq('id', providerProfileProviderId).single();
    } catch (_) {
      return false;
    }
    try {
      await client.from('jobs').select('id').eq('id', jobId).single();
    } catch (_) {
      return false;
    }
    try {
      await client.from('offers').select('id').eq('id', offerId).single();
    } catch (_) {
      return false;
    }
    return true;
  }

  static Future<void> cleanTestData(
    SupabaseClient client, {
    String? conversationId,
  }) async {
    if (conversationId != null) {
      try {
        await client.from('messages').delete().eq('conversation_id', conversationId);
      } catch (_) {}
      try {
        await client.from('conversations').delete().eq('id', conversationId);
      } catch (_) {}
    }
  }
}
