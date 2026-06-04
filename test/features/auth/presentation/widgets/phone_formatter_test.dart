import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/presentation/widgets/phone_formatter.dart';

void main() {
  group('PhoneFormatter', () {
    test('formats local mobile number', () {
      final formatter = PhoneFormatter();

      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '5321234567',
          selection: TextSelection.collapsed(offset: 10),
        ),
      );

      expect(result.text, '532 123 45 67');
    });

    test('drops leading zero while formatting', () {
      final formatter = PhoneFormatter();

      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '05321234567',
          selection: TextSelection.collapsed(offset: 11),
        ),
      );

      expect(result.text, '532 123 45 67');
    });
  });
}
