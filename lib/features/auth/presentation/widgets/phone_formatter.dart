import 'package:flutter/services.dart';

class PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final trimmed = newValue.text.trimLeft();
    final hasPlus = trimmed.startsWith('+');
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final maxDigits = hasPlus ? 15 : 15;
    if (digits.length > maxDigits) return oldValue;

    final sanitized = hasPlus ? '+$digits' : digits;
    final selectionIndex = sanitized.length.clamp(0, sanitized.length);

    return TextEditingValue(
      text: sanitized,
      selection: TextSelection.collapsed(offset: selectionIndex),
    );
  }
}
