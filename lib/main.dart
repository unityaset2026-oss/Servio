import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/config/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseConfig.initialize();
  await initializeDateFormatting('tr_TR', null);

  // Initialize Firebase for FCM push notifications (non-web platforms).
  // Requires native config files (google-services.json for Android,
  // GoogleService-Info.plist for iOS). If missing, generate via:
  //   dart pub global activate flutterfire_cli
  //   flutterfire configure --project=<firebase-project-id>
  if (!kIsWeb && AppConfig.fcmEnabled) {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Firebase init failed: $e');
    }
  }

  runApp(const ProviderScope(child: ServioApp()));
}
