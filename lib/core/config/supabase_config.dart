import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_config.dart';

class SupabaseConfig {
  const SupabaseConfig._();

  static bool get hasCredentials {
    return AppConfig.supabaseUrl.isNotEmpty &&
        AppConfig.supabaseAnonKey.isNotEmpty;
  }

  static Future<void> initialize() async {
    if (!hasCredentials) return;

    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }
}
