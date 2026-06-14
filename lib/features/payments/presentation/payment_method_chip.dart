import 'package:flutter/material.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';

/// A small neutral chip naming a non-cash settlement method (goods / forgiven),
/// so users can see why a payment didn't move the kassa. Renders nothing for
/// ordinary cash/bank/mixed payments, so callers can drop it in unconditionally.
class PaymentMethodChip extends StatelessWidget {
  final PaymentMethod method;

  const PaymentMethodChip({super.key, required this.method});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final String? label = switch (method) {
      PaymentMethod.goods => l.methodGoods,
      PaymentMethod.forgiven => l.methodForgiven,
      PaymentMethod.cash || PaymentMethod.bank || PaymentMethod.mixed => null,
    };
    if (label == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            method == PaymentMethod.goods
                ? Icons.inventory_2_outlined
                : Icons.volunteer_activism_outlined,
            size: 12,
            color: AppColors.text2,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
        ],
      ),
    );
  }
}
