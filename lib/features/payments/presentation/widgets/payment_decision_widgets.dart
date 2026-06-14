import 'package:flutter/material.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';

/// Small chip shown in a parse preview when the resolved action is a payment
/// (töleg) rather than a new debt. Used by both Smart Add and Voice.
class PaymentKindChip extends StatelessWidget {
  final PaymentDirection direction;
  final AppLocalizations l10n;

  const PaymentKindChip({
    super.key,
    required this.direction,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final isReceived = direction == PaymentDirection.received;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.infoSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isReceived ? Icons.call_received_rounded : Icons.call_made_rounded,
            size: 13,
            color: AppColors.infoOn,
          ),
          const SizedBox(width: 4),
          Text(
            l10n.optionPayment,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.infoOn,
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-segment toggle that lets the user confirm whether an incoming/outgoing
/// amount SETTLES an existing balance (payment) or creates a NEW debt. Shown
/// only when the contact actually has a balance that could be settled.
class PaymentDecisionToggle extends StatelessWidget {
  final bool isPayment;
  final ValueChanged<bool> onChanged;
  final AppLocalizations l10n;

  const PaymentDecisionToggle({
    super.key,
    required this.isPayment,
    required this.onChanged,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _seg(
                  label: l10n.optionPayment,
                  selected: isPayment,
                  onTap: () => onChanged(true),
                ),
              ),
              Expanded(
                child: _seg(
                  label: l10n.optionNewDebt,
                  selected: !isPayment,
                  onTap: () => onChanged(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isPayment ? l10n.paymentSettleHint : l10n.newDebtHint,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _seg({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.text2,
          ),
        ),
      ),
    );
  }
}
