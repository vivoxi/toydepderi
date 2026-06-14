import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/add/action_first_logic.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';

void main() {
  group('netDelta', () {
    const amount = 100;

    test('debtPayment shrinks the balance toward zero per direction', () {
      expect(
        ActionFirstLogic.netDelta(
          action: LedgerActionKind.moneyIn,
          intent: IntentKind.debtPayment,
          amount: amount,
        ),
        -amount,
      );
      expect(
        ActionFirstLogic.netDelta(
          action: LedgerActionKind.goodsIn,
          intent: IntentKind.debtPayment,
          amount: amount,
        ),
        -amount,
      );
      expect(
        ActionFirstLogic.netDelta(
          action: LedgerActionKind.moneyOut,
          intent: IntentKind.debtPayment,
          amount: amount,
        ),
        amount,
      );
      expect(
        ActionFirstLogic.netDelta(
          action: LedgerActionKind.goodsOut,
          intent: IntentKind.debtPayment,
          amount: amount,
        ),
        amount,
      );
    });

    test('newDebt grows the balance per direction', () {
      expect(
        ActionFirstLogic.netDelta(
          action: LedgerActionKind.moneyOut,
          intent: IntentKind.newDebt,
          amount: amount,
        ),
        amount,
      );
      expect(
        ActionFirstLogic.netDelta(
          action: LedgerActionKind.goodsOut,
          intent: IntentKind.newDebt,
          amount: amount,
        ),
        amount,
      );
      expect(
        ActionFirstLogic.netDelta(
          action: LedgerActionKind.moneyIn,
          intent: IntentKind.newDebt,
          amount: amount,
        ),
        -amount,
      );
      expect(
        ActionFirstLogic.netDelta(
          action: LedgerActionKind.goodsIn,
          intent: IntentKind.newDebt,
          amount: amount,
        ),
        -amount,
      );
    });

    test('non-debt intents do not move the balance', () {
      for (final intent in [
        IntentKind.paidNow,
        IntentKind.expense,
        IntentKind.cashAdjustmentOut,
        IntentKind.cashDeposit,
      ]) {
        expect(
          ActionFirstLogic.netDelta(
            action: LedgerActionKind.goodsOut,
            intent: intent,
            amount: amount,
          ),
          0,
          reason: '$intent should leave the balance unchanged',
        );
      }
    });
  });

  group('kassaDelta', () {
    const amount = 100;

    test('cashDeposit adds, expense and cashAdjustment subtract', () {
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.moneyIn,
          intent: IntentKind.cashDeposit,
          amount: amount,
          paymentMethod: PaymentMethod.cash,
        ),
        amount,
      );
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.moneyOut,
          intent: IntentKind.expense,
          amount: amount,
          paymentMethod: PaymentMethod.cash,
        ),
        -amount,
      );
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.moneyOut,
          intent: IntentKind.cashAdjustmentOut,
          amount: amount,
          paymentMethod: PaymentMethod.cash,
        ),
        -amount,
      );
    });

    test('cash debt payment moves cash by direction', () {
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.moneyIn,
          intent: IntentKind.debtPayment,
          amount: amount,
          paymentMethod: PaymentMethod.cash,
        ),
        amount,
      );
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.moneyOut,
          intent: IntentKind.debtPayment,
          amount: amount,
          paymentMethod: PaymentMethod.cash,
        ),
        -amount,
      );
    });

    test('bank debt payment does not move cash', () {
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.moneyIn,
          intent: IntentKind.debtPayment,
          amount: amount,
          paymentMethod: PaymentMethod.bank,
        ),
        isNull,
      );
    });

    test('goods debt payment does not move cash', () {
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.goodsOut,
          intent: IntentKind.debtPayment,
          amount: amount,
          paymentMethod: PaymentMethod.cash,
        ),
        isNull,
      );
    });

    test('moneyOut + newDebt inverts kassa (dueCash lends out cash)', () {
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.moneyOut,
          intent: IntentKind.newDebt,
          amount: amount,
          paymentMethod: PaymentMethod.cash,
        ),
        -amount,
      );
    });

    test('moneyIn + newDebt adds cash (dueCash takes cash in)', () {
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.moneyIn,
          intent: IntentKind.newDebt,
          amount: amount,
          paymentMethod: PaymentMethod.cash,
        ),
        amount,
      );
    });

    test('goods newDebt leaves cash untouched (stays on the ledger)', () {
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.goodsOut,
          intent: IntentKind.newDebt,
          amount: amount,
          paymentMethod: PaymentMethod.cash,
        ),
        isNull,
      );
    });

    test('paidNow: goodsOut adds cash, goodsIn subtracts', () {
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.goodsOut,
          intent: IntentKind.paidNow,
          amount: amount,
          paymentMethod: PaymentMethod.cash,
        ),
        amount,
      );
      expect(
        ActionFirstLogic.kassaDelta(
          action: LedgerActionKind.goodsIn,
          intent: IntentKind.paidNow,
          amount: amount,
          paymentMethod: PaymentMethod.cash,
        ),
        -amount,
      );
    });
  });
}
