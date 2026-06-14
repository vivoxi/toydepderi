import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/utils/money.dart';

void main() {
  group('parseMoneyToCents', () {
    test('parses integers and decimals to cents', () {
      expect(parseMoneyToCents('10'), 1000);
      expect(parseMoneyToCents('12.50'), 1250);
      expect(parseMoneyToCents(' 7.99 '), 799);
    });

    test('accepts comma as a decimal separator', () {
      expect(parseMoneyToCents('3,25'), 325);
    });

    test('rounds to the nearest cent', () {
      expect(parseMoneyToCents('0.005'), 1);
      expect(parseMoneyToCents('0.004'), 0);
    });

    test('throws on empty or malformed input', () {
      expect(() => parseMoneyToCents(''), throwsFormatException);
      expect(() => parseMoneyToCents('.'), throwsFormatException);
      expect(() => parseMoneyToCents('abc'), throwsFormatException);
    });
  });

  group('tryParseMoneyToCents', () {
    test('matches parseMoneyToCents for valid input', () {
      expect(tryParseMoneyToCents('10'), 1000);
      expect(tryParseMoneyToCents('12,50'), 1250);
    });

    test('returns null instead of throwing on empty or partial input', () {
      expect(tryParseMoneyToCents(''), isNull);
      expect(tryParseMoneyToCents('  '), isNull);
      expect(tryParseMoneyToCents('.'), isNull);
      expect(tryParseMoneyToCents('abc'), isNull);
    });
  });
}
