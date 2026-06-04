import 'package:flutter/services.dart';

class PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final rawDigits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final digits = rawDigits.startsWith('0')
        ? rawDigits.substring(1)
        : rawDigits;

    // Max 10 digits (5XXXXXXXXX).
    if (digits.length > 10) return oldValue;

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 0) {
        buffer.write(digits[i]);
      } else if (i == 3 || i == 6 || i == 8) {
        buffer.write(' ${digits[i]}');
      } else {
        buffer.write(digits[i]);
      }
    }

    final formatted = buffer.toString();
    final selectionIndex =
        formatted.length -
        (digits.length - newValue.selection.end).clamp(0, formatted.length);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: selectionIndex),
    );
  }
}
