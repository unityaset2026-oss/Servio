import 'package:supabase_flutter/supabase_flutter.dart';

import 'integration_env.dart';

class TestAuth {
  const TestAuth._();

  static Future<SupabaseClient> initialize() async {
    if (!IntegrationEnv.isConfigured) {
      throw Exception(
        'E2E test credentials not configured. Provide '
        '--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=... '
        '--dart-define=E2E_CUSTOMER_EMAIL=... --dart-define=E2E_CUSTOMER_PASSWORD=... '
        '--dart-define=E2E_PROVIDER_EMAIL=... --dart-define=E2E_PROVIDER_PASSWORD=...',
      );
    }

    await Supabase.initialize(
      url: IntegrationEnv.supabaseUrl,
      anonKey: IntegrationEnv.supabaseAnonKey,
    );

    return Supabase.instance.client;
  }

  static Future<Session> signIn(
    SupabaseClient client, {
    required String email,
    required String password,
  }) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response.session!;
  }

  static Future<Session> signInCustomer(SupabaseClient client) async {
    return signIn(
      client,
      email: IntegrationEnv.customerEmail,
      password: IntegrationEnv.customerPassword,
    );
  }

  static Future<Session> signInProvider(SupabaseClient client) async {
    return signIn(
      client,
      email: IntegrationEnv.providerEmail,
      password: IntegrationEnv.providerPassword,
    );
  }

  static Future<Session> signInStranger(SupabaseClient client) async {
    return signIn(
      client,
      email: IntegrationEnv.strangerEmail,
      password: IntegrationEnv.strangerPassword,
    );
  }

  static Future<void> signOut(SupabaseClient client) async {
    await client.auth.signOut();
  }
}
