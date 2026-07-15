import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/widgets.dart' show FlutterError;

import '../config/app_config.dart';

class CrashReportingService {
  const CrashReportingService._();

  static bool get _isEnabled =>
      !kIsWeb && AppConfig.crashlyticsEnabled && Firebase.apps.isNotEmpty;

  static Future<void> setCollectionEnabled() async {
    if (!_isEnabled) return;
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode || AppConfig.crashlyticsTestEnabled,
    );
  }

  static void setupGlobalErrorHandlers() {
    if (!_isEnabled) return;

    FlutterError.onError = (errorDetails) {
      if (kDebugMode) {
        FlutterError.presentError(errorDetails);
      }
      unawaited(
        FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails),
      );
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true),
      );
      return true;
    };
  }

  static void recordNonFatal(Object error, StackTrace stack, {String? reason}) {
    if (!_isEnabled) return;
    unawaited(
      FirebaseCrashlytics.instance.recordError(error, stack, reason: reason),
    );
  }

  static Future<void> crash() async {
    if (!_isEnabled) return;
    if (!AppConfig.crashlyticsTestEnabled) return;
    FirebaseCrashlytics.instance.crash();
  }
}
