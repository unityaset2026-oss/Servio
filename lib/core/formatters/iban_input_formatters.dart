import 'package:flutter/services.dart';

class IbanInputFormatters {
  const IbanInputFormatters._();

  /// Türkiye IBAN girişini TR formatında sınırlar ve 4'lü gruplar halinde biçimler.
  static TextInputFormatter trIban({int maxLength = 26}) {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      final cleaned = newValue.text
          .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
          .toUpperCase();

      if (cleaned.isEmpty) {
        return newValue.copyWith(text: '');
      }

      final limited = cleaned.length > maxLength
          ? cleaned.substring(0, maxLength)
          : cleaned;
      final formatted = _groupByFour(limited);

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
