import 'package:flutter/services.dart';

class IbanInputFormatters {
  const IbanInputFormatters._();

  /// Türkiye IBAN girişini otomatik TR prefix ve sadece rakam girişiyle sınırlar.
  ///
  /// - TR prefix'i otomatik eklenir, silinemez.
  /// - TR sonrası sadece 24 rakam kabul edilir, harfler yok sayılır.
  /// - 4'lü gruplar halinde biçimlenir: TR00 0000 0000 0000 0000 0000 00
  /// - Paste ile gelen TR33 0001... gibi değerler normalize edilir.
  static TextInputFormatter trIban({int maxLength = 26}) {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      final raw = newValue.text.toUpperCase();

      // Normalize: remove all non-alpha-numeric, then strip any existing TR prefix
      final cleaned = raw.replaceAll(RegExp(r'[^A-Z0-9]'), '');
      final withoutPrefix = cleaned.startsWith('TR') ? cleaned.substring(2) : cleaned;

      // Keep only digits after TR prefix
      final digitsOnly = withoutPrefix.replaceAll(RegExp(r'[^0-9]'), '');

      // Limit to 24 digits after TR
      final limitedDigits = digitsOnly.length > 24 ? digitsOnly.substring(0, 24) : digitsOnly;

      if (limitedDigits.isEmpty && (oldValue.text.isEmpty || oldValue.text == 'TR')) {
        return const TextEditingValue(
          text: 'TR',
          selection: TextSelection.collapsed(offset: 2),
        );
      }

      final full = 'TR$limitedDigits';
      final formatted = _groupByFour(full);

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    });
  }

  static String _groupByFour(String value) {
    final buffer = StringBuffer();
    for (var i = 0; i < value.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(value[i]);
    }
    return buffer.toString();
  }
}
