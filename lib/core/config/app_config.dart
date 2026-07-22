class AppConfig {
  const AppConfig._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const r2PublicUrl = String.fromEnvironment('R2_PUBLIC_URL');
  static const googleMapsApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');
  static const fcmEnabled = bool.fromEnvironment('FCM_ENABLED', defaultValue: true);
  static const crashlyticsEnabled = bool.fromEnvironment('CRASHLYTICS_ENABLED', defaultValue: true);
  static const crashlyticsTestEnabled = bool.fromEnvironment('CRASHLYTICS_TEST_ENABLED', defaultValue: false);
}
