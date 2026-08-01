import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/config/supabase_config.dart';
import 'core/cache/hive_cache_store.dart';
import 'core/services/crash_reporting_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox<String>(HiveCacheStore.boxName);
  unawaited(HiveCacheStore.cleanExpired());

  await SupabaseConfig.initialize();

  final firebaseNeeded =
      !kIsWeb && (AppConfig.fcmEnabled || AppConfig.crashlyticsEnabled);
  bool firebaseInitialized = false;

  if (firebaseNeeded) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      firebaseInitialized = true;
    } catch (e) {
      debugPrint('Firebase init failed: $e');
    }
  }

  if (firebaseInitialized && AppConfig.crashlyticsEnabled) {
    await CrashReportingService.setCollectionEnabled();
    CrashReportingService.setupGlobalErrorHandlers();
  }

  runApp(const ProviderScope(child: ServioApp()));
}
