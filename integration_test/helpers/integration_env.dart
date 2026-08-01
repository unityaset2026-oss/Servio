class IntegrationEnv {
  const IntegrationEnv._();

  static String get supabaseUrl =>
      const String.fromEnvironment('SUPABASE_URL');

  static String get supabaseAnonKey =>
      const String.fromEnvironment('SUPABASE_ANON_KEY');

  static String get customerEmail =>
      const String.fromEnvironment('E2E_CUSTOMER_EMAIL');

  static String get customerPassword =>
      const String.fromEnvironment('E2E_CUSTOMER_PASSWORD');

  static String get providerEmail =>
      const String.fromEnvironment('E2E_PROVIDER_EMAIL');

  static String get providerPassword =>
      const String.fromEnvironment('E2E_PROVIDER_PASSWORD');

  static String get strangerEmail =>
      const String.fromEnvironment('E2E_STRANGER_EMAIL');

  static String get strangerPassword =>
      const String.fromEnvironment('E2E_STRANGER_PASSWORD');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      customerEmail.isNotEmpty &&
      customerPassword.isNotEmpty &&
      providerEmail.isNotEmpty &&
      providerPassword.isNotEmpty;
}
