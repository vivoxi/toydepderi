import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/services/currency_service.dart';

void main() {
  late CurrencyService svc;

  setUp(() => svc = CurrencyService());

  group('toTmt', () {
    test('USD at rate 20 → multiplies by rate', () {
      expect(svc.toTmt(10000, 'USD', 20.0), equals(200000));
    });
    test('USD at rate 3.5 → correct multiplication', () {
      expect(svc.toTmt(5000, 'USD', 3.5), equals(17500));
    });
    test('TMT stays same regardless of rate', () {
      expect(svc.toTmt(50000, 'TMT', 20.0), equals(50000));
    });
    test('rounds converted cents to nearest cent', () {
      expect(svc.toTmt(1001, 'TMT', 20.0), equals(1001));
      expect(svc.toTmt(134, 'USD', 20.0), equals(2680));
    });
    test('zero amount returns zero', () {
      expect(svc.toTmt(0, 'USD', 20.0), equals(0));
    });
    test('non-TMT conversion requires a positive rate', () {
      expect(() => svc.toTmt(10000, 'USD', 0.0), throwsArgumentError);
    });
  });

  group('toUsd', () {
    test('TMT at rate 20 → divides by rate', () {
      expect(svc.toUsd(200000, 'TMT', 20.0), equals(10000));
    });
    test('TMT at rate 3.5 → correct division', () {
      expect(svc.toUsd(17500, 'TMT', 3.5), equals(5000));
    });
    test('USD stays same regardless of rate', () {
      expect(svc.toUsd(10000, 'USD', 20.0), equals(10000));
    });
    test('rounds converted cents to nearest cent', () {
      expect(svc.toUsd(1001, 'USD', 20.0), equals(1001));
      expect(svc.toUsd(10000, 'TMT', 3.0), equals(3333));
    });
    test('zero amount returns zero', () {
      expect(svc.toUsd(0, 'TMT', 20.0), equals(0));
    });
    test('non-USD conversion requires a positive rate', () {
      expect(() => svc.toUsd(10000, 'TMT', 0.0), throwsArgumentError);
    });
  });

  group('formatAmount', () {
    test('positive TMT amount contains currency symbol', () {
      final result = svc.formatAmount(1250000, 'TMT');
      expect(result, contains('TMT'));
      expect(result, contains('12,500'));
    });
    test('positive USD amount contains currency symbol', () {
      final result = svc.formatAmount(10000, 'USD');
      expect(result, contains('USD'));
      expect(result, contains('100'));
    });
    test('zero amount formats without error', () {
      final result = svc.formatAmount(0, 'TMT');
      expect(result, isNotEmpty);
    });
  });

  group('formatAmountInDisplayCurrency', () {
    test('display TMT → returns TMT value', () {
      final result = svc.formatAmountInDisplayCurrency(
          amountTmt: 1000000, amountUsd: 50000, displayCurrency: 'TMT');
      expect(result, contains('TMT'));
      expect(result, contains('10,000'));
    });
    test('display USD → returns USD value', () {
      final result = svc.formatAmountInDisplayCurrency(
          amountTmt: 1000000, amountUsd: 50000, displayCurrency: 'USD');
      expect(result, contains('USD'));
      expect(result, contains('500'));
    });
  });
}
