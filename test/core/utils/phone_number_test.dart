import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/utils/phone_number.dart';

void main() {
  group('phone number helpers', () {
    test('normalizes Turkish mobile numbers to local 10 digits', () {
      expect(normalizeTurkishMobileNumber('532 123 45 67'), '5321234567');
      expect(normalizeTurkishMobileNumber('05321234567'), '5321234567');
      expect(normalizeTurkishMobileNumber('+90 532 123 45 67'), '5321234567');
    });

    test('formats local mobile number for display', () {
      expect(formatTurkishMobileNumber('5321234567'), '532 123 45 67');
    });

    test('validates Turkish mobile numbers', () {
      expect(isValidTurkishMobileNumber('5321234567'), isTrue);
      expect(isValidTurkishMobileNumber('2321234567'), isFalse);
      expect(isValidTurkishMobileNumber('53212345678'), isFalse);
    });
  });
}
