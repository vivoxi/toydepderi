import 'package:toy_depderi/features/payments/domain/payment_method.dart';

/// The four top-level ledger actions a user can start from the add sheet.
enum LedgerActionKind { moneyIn, moneyOut, goodsOut, goodsIn }

/// What the action *means* for the ledger once a person (or no person) is
/// chosen. This is the second decision in the action-first flow.
enum IntentKind {
  newDebt,
  debtPayment,
  paidNow,
  expense,
  cashAdjustmentOut,
  cashDeposit,
}

/// Pure balance and cash-preview math for the action-first add sheet.
class ActionFirstLogic {
  const ActionFirstLogic._();

  /// Signed change to the contact's net balance (receivable − payable) for the
  /// preview, in the same currency as [amount]. Positive means "they owe me
  /// more"; negative means "I owe them more".
  static int netDelta({
    required LedgerActionKind action,
    required IntentKind? intent,
    required int amount,
  }) {
    if (intent == IntentKind.debtPayment) {
      return switch (action) {
        LedgerActionKind.moneyIn || LedgerActionKind.goodsIn => -amount,
        LedgerActionKind.moneyOut || LedgerActionKind.goodsOut => amount,
      };
    }
    if (intent == IntentKind.newDebt) {
      return switch (action) {
        LedgerActionKind.moneyOut || LedgerActionKind.goodsOut => amount,
        LedgerActionKind.moneyIn || LedgerActionKind.goodsIn => -amount,
      };
    }
    return 0;
  }

  /// Signed change to the cash box (kassa) for the preview, in TMT.
  /// Returns null when this combination does not move cash (e.g. bank
  /// settlement, or a goods debt that stays on the ledger).
  static int? kassaDelta({
    required LedgerActionKind action,
    required IntentKind? intent,
    required int amount,
    required PaymentMethod paymentMethod,
  }) {
    if (intent == IntentKind.cashDeposit) return amount;
    if (intent == IntentKind.cashAdjustmentOut ||
        intent == IntentKind.expense) {
      return -amount;
    }
    if (intent == IntentKind.debtPayment) {
      if (paymentMethod == PaymentMethod.bank ||
          action == LedgerActionKind.goodsIn ||
          action == LedgerActionKind.goodsOut) {
        return null;
      }
      return action == LedgerActionKind.moneyIn ? amount : -amount;
    }
    if (intent == IntentKind.newDebt) {
      if (action == LedgerActionKind.moneyOut) return -amount;
      if (action == LedgerActionKind.moneyIn) return amount;
    }
    if (intent == IntentKind.paidNow) {
      return action == LedgerActionKind.goodsOut ? amount : -amount;
    }
    return null;
  }
}
