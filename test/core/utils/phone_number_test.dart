import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/utils/phone_number.dart';

void main() {
  group('phone number helpers', () {
    test('normalizes legacy Turkish mobile numbers to E.164', () {
      expect(normalizePhoneNumber('532 123 45 67'), '+905321234567');
      expect(normalizePhoneNumber('05321234567'), '+905321234567');
      expect(normalizePhoneNumber('+90 532 123 45 67'), '+905321234567');
    });

    test('formats Turkish numbers for display', () {
      expect(
        formatPhoneNumberForDisplay('+905321234567'),
        '+90 532 123 45 67',
      );
    });

    test('validates local Turkish and international numbers', () {
      expect(isValidPhoneNumber('5321234567'), isTrue);
      expect(isValidPhoneNumber('+14155552671'), isTrue);
      expect(isValidPhoneNumber('00442071838750'), isTrue);
      expect(isValidPhoneNumber('+01234567'), isFalse);
      expect(isValidPhoneNumber('4155552671'), isTrue);
    });

    test('keeps international numbers normalized', () {
      expect(normalizePhoneNumber('+1 (415) 555-2671'), '+14155552671');
      expect(formatPhoneNumberForDisplay('+14155552671'), '+14155552671');
    });
  });
}
