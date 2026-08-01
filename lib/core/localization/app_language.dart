import 'package:flutter/widgets.dart';

enum AppLanguage {
  tr,
  en;

  Locale get locale => Locale(code);

  String get code => switch (this) {
    AppLanguage.tr => 'tr',
    AppLanguage.en => 'en',
  };

  String get nativeName => switch (this) {
    AppLanguage.tr => 'Türkçe',
    AppLanguage.en => 'English',
  };

  static AppLanguage fromCode(String? code) {
    return switch (code?.toLowerCase()) {
      'en' => AppLanguage.en,
      'tr' => AppLanguage.tr,
      _ => AppLanguage.tr,
    };
  }
}
