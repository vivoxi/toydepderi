import 'package:flutter/material.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';

class AmountDisplayWidget extends StatelessWidget {
  final int amount;
  final String currency;
  final TextStyle? style;
  final bool colorCoded; // if true, positive amounts green, negative red

  const AmountDisplayWidget({
    super.key,
    required this.amount,
    required this.currency,
    this.style,
    this.colorCoded = false,
  });

  @override
  Widget build(BuildContext context) {
    final svc = CurrencyService();
    final formatted = svc.formatAmount(amount, currency);
    TextStyle effectiveStyle = style ?? DefaultTextStyle.of(context).style;

    if (colorCoded) {
      final color = amount >= 0 ? AppColors.positiveAmount : AppColors.negativeAmount;
      effectiveStyle = effectiveStyle.copyWith(color: color);
    }

    return Text(formatted, style: effectiveStyle);
  }
}
