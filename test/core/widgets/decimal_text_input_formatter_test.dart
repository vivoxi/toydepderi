import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/widgets/decimal_text_input_formatter.dart';

void main() {
  TextEditingValue edit(String text) => TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );

  group('DecimalTextInputFormatter', () {
    test('accepts empty, integer, and decimal values within range', () {
      final formatter = DecimalTextInputFormatter(decimalRange: 2);

      expect(formatter.formatEditUpdate(edit(''), edit('')).text, '');
      expect(formatter.formatEditUpdate(edit(''), edit('123')).text, '123');
      expect(formatter.formatEditUpdate(edit('123'), edit('123.45')).text,
          '123.45');
    });

    test('rejects edits that exceed the decimal range', () {
      final formatter = DecimalTextInputFormatter(decimalRange: 2);
      final oldValue = edit('123.45');

      expect(formatter.formatEditUpdate(oldValue, edit('123.456')), oldValue);
    });

    test('rejects non-numeric input without mutating the old value', () {
      final formatter = DecimalTextInputFormatter(decimalRange: 4);
      final oldValue = edit('12.3');

      expect(formatter.formatEditUpdate(oldValue, edit('12a.3')), oldValue);
    });
  });
}
