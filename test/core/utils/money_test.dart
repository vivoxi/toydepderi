import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/utils/money.dart';

void main() {
  group('formatMoney', () {
    test('formats zero with the default TMT unit', () {
      expect(formatMoney(0), '0 manat');
    });

    test('groups thousands with commas', () {
      expect(formatMoney(500000), '5,000 manat');
    });

    test('shows fractional cents without unnecessary trailing zeroes', () {
      expect(formatMoney(100050), '1,000.5 manat');
      expect(formatMoney(100005), '1,000.05 manat');
    });

    test('uses manat for TMT and USD for USD', () {
      expect(formatMoney(125000, 'TMT'), '1,250 manat');
      expect(formatMoney(125000, 'USD'), '1,250 USD');
    });

    test('formats large values', () {
      expect(formatMoney(123456789), '1,234,567.89 manat');
      expect(formatMoney(9876543210, 'USD'), '98,765,432.1 USD');
    });
  });

  group('parseMoneyToCents', () {
    test('parses integer and decimal input', () {
      expect(parseMoneyToCents('5000'), 500000);
      expect(parseMoneyToCents('12.50'), 1250);
      expect(parseMoneyToCents('0.05'), 5);
    });

    test('accepts comma as a decimal separator', () {
      expect(parseMoneyToCents('5,5'), 550);
      expect(parseMoneyToCents('12,34'), 1234);
    });

    test('ignores surrounding whitespace', () {
      expect(parseMoneyToCents('  7.99  '), 799);
      expect(parseMoneyToCents('\t5,5\n'), 550);
    });

    test('rounds to the nearest cent', () {
      expect(parseMoneyToCents('0.005'), 1);
      expect(parseMoneyToCents('0.004'), 0);
    });

    test('throws FormatException on empty input', () {
      expect(() => parseMoneyToCents(''), throwsFormatException);
    });

    test('throws FormatException on non-numeric input', () {
      expect(() => parseMoneyToCents('abc'), throwsFormatException);
      expect(() => parseMoneyToCents('12 manat'), throwsFormatException);
    });
  });

  group('tryParseMoneyToCents', () {
    test('parses valid integer, decimal, comma, and whitespace input', () {
      expect(tryParseMoneyToCents('5000'), 500000);
      expect(tryParseMoneyToCents('12.50'), 1250);
      expect(tryParseMoneyToCents('5,5'), 550);
      expect(tryParseMoneyToCents('  7.99  '), 799);
    });

    test('returns null instead of throwing for empty input', () {
      expect(tryParseMoneyToCents(''), isNull);
      expect(tryParseMoneyToCents('  '), isNull);
    });

    test('returns null instead of throwing for garbage input', () {
      expect(tryParseMoneyToCents('abc'), isNull);
      expect(tryParseMoneyToCents('12 manat'), isNull);
    });
  });

  group('centsToInputText', () {
    test('renders whole amounts without decimals', () {
      expect(centsToInputText(0), '0');
      expect(centsToInputText(500000), '5000');
    });

    test('renders fractional amounts with exactly two decimal places', () {
      expect(centsToInputText(500050), '5000.50');
      expect(centsToInputText(500005), '5000.05');
      expect(centsToInputText(50), '0.50');
      expect(centsToInputText(5), '0.05');
    });

    test('round-trips through parseMoneyToCents', () {
      for (final cents in <int>[0, 5, 50, 1250, 500000, 500005, 500050]) {
        expect(parseMoneyToCents(centsToInputText(cents)), cents);
      }
    });
  });

  group('MoneyCents', () {
    test('asCents returns the unchanged integer value', () {
      expect(0.asCents, 0);
      expect(123456.asCents, 123456);
    });

    test('toDisplayAmount converts cents to the major unit', () {
      expect(0.toDisplayAmount(), 0.0);
      expect(5.toDisplayAmount(), 0.05);
      expect(500050.toDisplayAmount(), 5000.5);
    });
  });
}
