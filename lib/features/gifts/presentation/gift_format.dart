import 'package:intl/intl.dart';
import 'package:toy_depderi/features/gifts/data/gift_dao.dart';

final _money = NumberFormat('#,##0.##');

/// Formats a minor-unit amount with its currency, e.g. 500000 / 'TMT' →
/// "5,000 manat".
String formatMoney(int minorUnits, String currency) {
  final whole = minorUnits / 100;
  final unit = currency == 'USD' ? 'USD' : 'manat';
  return '${_money.format(whole)} $unit';
}

/// One-line "cash · item · item" summary of a gift, e.g.
/// "5,000 manat · haly · 1 janly". Empty string if the gift has nothing.
String formatGiftSummary(GiftWithDetails g) {
  final parts = <String>[
    if (g.gift.cashAmount > 0) formatMoney(g.gift.cashAmount, g.gift.currency),
    for (final it in g.items)
      it.quantity > 1 ? '${it.quantity} ${it.itemType}' : it.itemType,
  ];
  return parts.join(' · ');
}
