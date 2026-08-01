import 'package:flutter/services.dart';

class NumericInputFormatters {
  const NumericInputFormatters._();

  /// Sadece rakam girişine izin verir. Harf veya diğer karakterleri engeller.
  /// Paste işleminde sadece rakam olan kısmı alır.
  static TextInputFormatter digitsOnly({int? maxLength}) {
    final formatters = <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
    ];
    if (maxLength != null) {
      formatters.add(LengthLimitingTextInputFormatter(maxLength));
    }
    return _CompositeFormatter(formatters);
  }

  static TextInputFormatter identityOrTaxNumber({int maxLength = 20}) {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      final text = newValue.text.toUpperCase().replaceAll(
        RegExp(r'[^A-Z0-9]'),
        '',
      );
      final limited = text.length > maxLength
          ? text.substring(0, maxLength)
          : text;
      return TextEditingValue(
        text: limited,
        selection: TextSelection.collapsed(offset: limited.length),
      );
    });
  }

  /// Ondalıklı sayı girişine izin verir (virgül veya nokta destekli, noktaya çevirir).
  static TextInputFormatter decimalNumber({int maxDecimalDigits = 2}) {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      if (newValue.text.isEmpty) {
        return newValue;
      }

      // Virgülü noktaya çevir
      var text = newValue.text.replaceAll(',', '.');

      // Harf ve diğer istenmeyen karakterleri temizle (sadece rakam ve tek nokta kalmalı)
      final regExp = RegExp(r'[^\d.]');
      text = text.replaceAll(regExp, '');

      // Birden fazla nokta varsa ilkini tut, sonrakileri sil
      final parts = text.split('.');
      if (parts.length > 2) {
        text = '${parts[0]}.${parts.sublist(1).join('')}';
      }

      // Ondalık basamak sınırını kontrol et
      if (text.contains('.')) {
        final decimalParts = text.split('.');
        if (decimalParts.length > 1 &&
            decimalParts[1].length > maxDecimalDigits) {
          text =
              '${decimalParts[0]}.${decimalParts[1].substring(0, maxDecimalDigits)}';
        }
      }

      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
  }

  /// Para birimi için formatlayıcı (decimalNumber alias).
  static TextInputFormatter moneyAmount() => decimalNumber(maxDecimalDigits: 2);
}

class _CompositeFormatter extends TextInputFormatter {
  final List<TextInputFormatter> formatters;

  _CompositeFormatter(this.formatters);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var value = newValue;
    for (final formatter in formatters) {
      value = formatter.formatEditUpdate(oldValue, value);
    }
    return value;
  }
}
