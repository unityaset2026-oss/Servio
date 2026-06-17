import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/formatters/numeric_input_formatters.dart';

void main() {
  group('NumericInputFormatters', () {
    group('digitsOnly', () {
      final formatter = NumericInputFormatters.digitsOnly();

      test('allows only digits', () {
        const oldValue = TextEditingValue.empty;
        const newValue = TextEditingValue(text: '123');
        final result = formatter.formatEditUpdate(oldValue, newValue);
        expect(result.text, '123');
      });

      test('removes non-digits', () {
        const oldValue = TextEditingValue.empty;
        const newValue = TextEditingValue(text: '12a3');
        final result = formatter.formatEditUpdate(oldValue, newValue);
        expect(result.text, '123');
      });

      test('respects maxLength', () {
        final limitedFormatter = NumericInputFormatters.digitsOnly(maxLength: 3);
        const oldValue = TextEditingValue.empty;
        const newValue = TextEditingValue(text: '1234');
        final result = limitedFormatter.formatEditUpdate(oldValue, newValue);
        expect(result.text, '123');
      });
    });

    group('decimalNumber', () {
      final formatter = NumericInputFormatters.decimalNumber();

      test('allows digits and a single dot', () {
        const oldValue = TextEditingValue.empty;
        const newValue = TextEditingValue(text: '12.34');
        final result = formatter.formatEditUpdate(oldValue, newValue);
        expect(result.text, '12.34');
      });

      test('converts comma to dot', () {
        const oldValue = TextEditingValue.empty;
        const newValue = TextEditingValue(text: '12,34');
        final result = formatter.formatEditUpdate(oldValue, newValue);
        expect(result.text, '12.34');
      });

      test('prevents multiple dots', () {
        const oldValue = TextEditingValue.empty;
        const newValue = TextEditingValue(text: '12.3.4');
        final result = formatter.formatEditUpdate(oldValue, newValue);
        expect(result.text, '12.34');
      });

      test('respects maxDecimalDigits', () {
        const oldValue = TextEditingValue.empty;
        const newValue = TextEditingValue(text: '12.345');
        final result = formatter.formatEditUpdate(oldValue, newValue);
        expect(result.text, '12.34');
      });

      test('removes alphabetical characters while preserving digits and dot', () {
        const oldValue = TextEditingValue.empty;
        const newValue = TextEditingValue(text: '1a2.b3');
        final result = formatter.formatEditUpdate(oldValue, newValue);
        expect(result.text, '12.3');
      });
    });
  });
}
