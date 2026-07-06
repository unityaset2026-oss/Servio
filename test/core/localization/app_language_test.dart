import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/localization/app_language.dart';

void main() {
  group('AppLanguage', () {
    test('maps supported language codes', () {
      expect(AppLanguage.fromCode('tr'), AppLanguage.tr);
      expect(AppLanguage.fromCode('en'), AppLanguage.en);
    });

    test('falls back to Turkish for missing or unsupported codes', () {
      expect(AppLanguage.fromCode(null), AppLanguage.tr);
      expect(AppLanguage.fromCode('de'), AppLanguage.tr);
    });

    test('exposes locale and native names', () {
      expect(AppLanguage.tr.locale.languageCode, 'tr');
      expect(AppLanguage.en.locale.languageCode, 'en');
      expect(AppLanguage.tr.nativeName, 'Türkçe');
      expect(AppLanguage.en.nativeName, 'English');
    });
  });
}
