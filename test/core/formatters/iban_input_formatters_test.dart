import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/formatters/iban_input_formatters.dart';

void main() {
  group('IbanInputFormatters', () {
    final formatter = IbanInputFormatters.trIban();

    test('uppercases and groups input by four', () {
      const oldValue = TextEditingValue.empty;
      const newValue = TextEditingValue(text: 'tr330006100519786457841326');

      final result = formatter.formatEditUpdate(oldValue, newValue);

      expect(result.text, 'TR33 0006 1005 1978 6457 8413 26');
    });

    test('strips invalid characters and limits to 26 alphanumeric chars', () {
      const oldValue = TextEditingValue.empty;
      const newValue = TextEditingValue(
        text: 'TR33-0006-1005-1978-6457-8413-2600-EXTRA',
      );

      final result = formatter.formatEditUpdate(oldValue, newValue);

      expect(result.text.replaceAll(' ', '').length, 26);
      expect(result.text.replaceAll(' ', ''), 'TR330006100519786457841326');
    });
  });
}
