import 'package:intl/intl.dart';
import 'package:toy_depderi/core/utils/money.dart';

class CurrencyService {
  static const int moneyScale = 2;

  /// Converts [amount] to TMT equivalent.
  /// If [currency] is 'TMT', returns [amount] unchanged.
  /// If [currency] is 'USD', multiplies by [rate].
  int toTmt(int amount, String currency, double rate) {
    if (currency == 'TMT') return amount;
    _requirePositiveRate(rate);
    return (amount * rate).round();
  }

  /// Converts [amount] to USD equivalent.
  /// If [currency] is 'USD', returns [amount] unchanged.
  /// If [currency] is 'TMT', divides by [rate].
  int toUsd(int amount, String currency, double rate) {
    if (currency == 'USD') return amount;
    _requirePositiveRate(rate);
    return (amount / rate).round();
  }

  /// Formats [amount] with its [currency] label (e.g., "12 500.00 TMT").
  String formatAmount(int amount, String currency) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return '${formatter.format(amount.toDisplayAmount())} $currency';
  }

  /// Formats the amount in the given [displayCurrency].
  /// Uses [amountTmt] when displayCurrency is 'TMT', [amountUsd] when 'USD'.
  String formatAmountInDisplayCurrency({
    required int amountTmt,
    required int amountUsd,
    required String displayCurrency,
  }) {
    if (displayCurrency == 'USD') {
      return formatAmount(amountUsd, 'USD');
    }
    return formatAmount(amountTmt, 'TMT');
  }

  void _requirePositiveRate(double rate) {
    if (rate <= 0) {
      throw ArgumentError.value(rate, 'rate', 'Exchange rate must be positive');
    }
  }
}
