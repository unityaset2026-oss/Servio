import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';

const _preferredLanguageKey = 'servio.preferred_language';

class LocaleController extends StateNotifier<AppLanguage> {
  LocaleController() : super(_initialLanguage()) {
    _loadCachedLanguage();
  }

  static AppLanguage _initialLanguage() {
    final platformCode = PlatformDispatcher.instance.locale.languageCode;
    return AppLanguage.fromCode(platformCode);
  }

  Future<void> _loadCachedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedCode = prefs.getString(_preferredLanguageKey);
    if (cachedCode == null) return;
    state = AppLanguage.fromCode(cachedCode);
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_preferredLanguageKey, language.code);
  }

  Future<void> syncFromProfile(String? languageCode) async {
    if (languageCode == null) return;
    final language = AppLanguage.fromCode(languageCode);
    if (state == language) return;
    await setLanguage(language);
  }
}
