import 'package:flutter/services.dart';

class DecimalTextInputFormatter extends TextInputFormatter {
  DecimalTextInputFormatter({this.decimalRange = 2})
      : _expression = RegExp(
          r'^\d*(\.\d{0,' + decimalRange.toString() + r'})?$',
        );

  final int decimalRange;
  final RegExp _expression;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty || _expression.hasMatch(newValue.text)) {
      return newValue;
    }

    return oldValue;
  }
}
