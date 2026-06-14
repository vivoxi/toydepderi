import 'package:intl/intl.dart';

extension MoneyCents on int {
  int get asCents => this;

  double toDisplayAmount() => this / 100.0;
}

final _moneyFormat = NumberFormat('#,##0.##');

/// Formats minor units + currency for display, e.g. 500000 / 'TMT' →
/// "5,000 manat". Currency is 'TMT' (manat) or 'USD'.
String formatMoney(int cents, [String currency = 'TMT']) {
  final unit = currency == 'USD' ? 'USD' : 'manat';
  return '${_moneyFormat.format(cents / 100)} $unit';
}

/// Parses a user-entered money string into integer cents.
///
/// Throws [FormatException] when [input] is empty or not a valid number.
/// Prefer [tryParseMoneyToCents] anywhere the value can be read while the
/// field is still empty or mid-edit (build methods, `onChanged`, enable/disable
/// getters) — `double.parse` throwing there crashes the widget tree.
int parseMoneyToCents(String input) {
  return (double.parse(input.trim().replaceAll(',', '.')) * 100).round();
}

/// Total (non-throwing) variant of [parseMoneyToCents].
///
/// Returns `null` for empty or malformed input instead of throwing, so callers
/// can branch safely without a try/catch.
int? tryParseMoneyToCents(String input) {
  final value = double.tryParse(input.trim().replaceAll(',', '.'));
  return value == null ? null : (value * 100).round();
}

String centsToInputText(int cents) {
  final amount = cents.toDisplayAmount();
  return amount.toStringAsFixed(amount == amount.truncateToDouble() ? 0 : 2);
}
