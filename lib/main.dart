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

  // Firebase is required before FCM. Must complete before runApp
  // so FcmInitializer does not start without Firebase ready.
  if (!kIsWeb && AppConfig.fcmEnabled) {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Firebase init failed: $e');
    }
  }

  runApp(const ProviderScope(child: ServioApp()));
}
