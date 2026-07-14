import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/presentation/widgets/phone_formatter.dart';

void main() {
  group('PhoneFormatter', () {
    test('keeps a sanitized international number', () {
      final formatter = PhoneFormatter();

      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '+1 (415) 555-2671',
          selection: TextSelection.collapsed(offset: 17),
        ),
      );

      expect(result.text, '+14155552671');
    });

    test('keeps only digits for local input', () {
      final formatter = PhoneFormatter();

      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '05321234567',
          selection: TextSelection.collapsed(offset: 11),
        ),
      );

      expect(result.text, '05321234567');
    });
  });
}
