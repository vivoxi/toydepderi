import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/features/gifts/data/gift_dao.dart';

export 'package:toy_depderi/core/utils/money.dart' show formatMoney;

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
