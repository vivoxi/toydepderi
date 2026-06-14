import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/kassa/domain/kassa_ledger.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';

Entry _entry({
  required String id,
  required EntryType type,
  required SettlementType settlement,
  required int amountTmt,
  required DateTime date,
  bool isDeleted = false,
}) =>
    Entry(
      id: id,
      contactId: 'c1',
      entryType: type,
      amount: amountTmt,
      currency: 'TMT',
      rate: 1,
      amountTmt: amountTmt,
      amountUsd: 0,
      settlementType: settlement,
      entryDate: date,
      status: EntryStatus.open,
      isDeleted: isDeleted,
      createdAt: date,
      updatedAt: date,
    );

Payment _payment({
  required String id,
  required PaymentDirection direction,
  required PaymentMethod method,
  required int amountTmt,
  required DateTime date,
  bool isDeleted = false,
}) =>
    Payment(
      id: id,
      contactId: 'c1',
      direction: direction,
      amount: amountTmt,
      currency: 'TMT',
      rate: 1.0,
      amountTmt: amountTmt,
      amountUsd: 0,
      method: method,
      paymentDate: date,
      isDeleted: isDeleted,
      createdAt: date,
      updatedAt: date,
    );

Expense _expense({
  required String id,
  required int amountTmt,
  required DateTime date,
  bool paidFromCash = true,
  bool isDeleted = false,
}) =>
    Expense(
      id: id,
      categoryId: 'cat-rent',
      amount: amountTmt,
      currency: 'TMT',
      rate: 1.0,
      amountTmt: amountTmt,
      amountUsd: 0,
      method: paidFromCash ? 'cash' : 'bank',
      expenseDate: date,
      paidFromCash: paidFromCash,
      isDeleted: isDeleted,
      createdAt: date,
      updatedAt: date,
    );

CashAdjustmentRow _adj({
  required String id,
  required String direction,
  required int amountTmt,
  required DateTime date,
  bool isDeleted = false,
}) =>
    CashAdjustmentRow(
      id: id,
      direction: direction,
      rate: 1.0,
      amountTmt: amountTmt,
      amountUsd: 0,
      adjustmentDate: date,
      isDeleted: isDeleted,
      createdAt: date,
      updatedAt: date,
    );

void main() {
  final d1 = DateTime(2026, 6, 1);
  final d2 = DateTime(2026, 6, 2);
  final d3 = DateTime(2026, 6, 3);

  group('buildKassaLedger', () {
    test('opening balance with no movements is the closing balance', () {
      final l = buildKassaLedger(
        openingCashTmt: 50000,
        payments: const [],
        expenses: const [],
        adjustments: const [],
      );
      expect(l.events, isEmpty);
      expect(l.closingBalanceTmt, 50000);
      expect(l.totalInTmt, 0);
      expect(l.totalOutTmt, 0);
    });

    test('each source type moves the balance in the right direction', () {
      final l = buildKassaLedger(
        openingCashTmt: 10000,
        entries: [
          _entry(
            id: 'cash-sale',
            type: EntryType.receivable,
            settlement: SettlementType.cash,
            amountTmt: 4000,
            date: d1,
          ),
          _entry(
            id: 'cash-purchase',
            type: EntryType.payable,
            settlement: SettlementType.mixed,
            amountTmt: 3000,
            date: d1,
          ),
        ],
        payments: [
          _payment(
              id: 'p-in',
              direction: PaymentDirection.received,
              method: PaymentMethod.cash,
              amountTmt: 30000,
              date: d1),
          _payment(
              id: 'p-out',
              direction: PaymentDirection.sent,
              method: PaymentMethod.cash,
              amountTmt: 5000,
              date: d2),
        ],
        expenses: [_expense(id: 'e1', amountTmt: 7000, date: d2)],
        adjustments: [
          _adj(id: 'a-in', direction: 'in', amountTmt: 2000, date: d3),
          _adj(id: 'a-out', direction: 'out', amountTmt: 1000, date: d3),
        ],
      );
      // 10000 + 4000 - 3000 + 30000 - 5000 - 7000 + 2000 - 1000
      expect(l.closingBalanceTmt, 30000);
      expect(l.totalInTmt, 36000);
      expect(l.totalOutTmt, 16000);
      expect(l.events.length, 7);
    });

    test('mixed-method payments are counted as cash (no split in schema)', () {
      final l = buildKassaLedger(
        openingCashTmt: 0,
        payments: [
          _payment(
              id: 'p-mixed',
              direction: PaymentDirection.received,
              method: PaymentMethod.mixed,
              amountTmt: 8000,
              date: d1),
        ],
        expenses: const [],
        adjustments: const [],
      );
      expect(l.closingBalanceTmt, 8000);
    });

    test('bank-method payments are NOT cash', () {
      final l = buildKassaLedger(
        openingCashTmt: 0,
        payments: [
          _payment(
              id: 'p-bank',
              direction: PaymentDirection.received,
              method: PaymentMethod.bank,
              amountTmt: 8000,
              date: d1),
        ],
        expenses: const [],
        adjustments: const [],
      );
      expect(l.events, isEmpty);
      expect(l.closingBalanceTmt, 0);
    });

    test('goods and forgiven payments never touch the kassa', () {
      final l = buildKassaLedger(
        openingCashTmt: 20000,
        payments: [
          _payment(
              id: 'p-goods',
              direction: PaymentDirection.sent,
              method: PaymentMethod.goods,
              amountTmt: 3000,
              date: d1),
          _payment(
              id: 'p-forgiven',
              direction: PaymentDirection.received,
              method: PaymentMethod.forgiven,
              amountTmt: 7000,
              date: d2),
        ],
        expenses: const [],
        adjustments: const [],
      );
      expect(l.events, isEmpty);
      expect(l.totalInTmt, 0);
      expect(l.totalOutTmt, 0);
      expect(l.closingBalanceTmt, 20000);
    });

    test('expense not paid from cash is excluded', () {
      final l = buildKassaLedger(
        openingCashTmt: 0,
        payments: const [],
        expenses: [
          _expense(id: 'e-bank', amountTmt: 9000, date: d1, paidFromCash: false)
        ],
        adjustments: const [],
      );
      expect(l.events, isEmpty);
      expect(l.closingBalanceTmt, 0);
    });

    test('soft-deleted rows are excluded everywhere', () {
      final l = buildKassaLedger(
        openingCashTmt: 0,
        entries: [
          _entry(
            id: 'entry',
            type: EntryType.receivable,
            settlement: SettlementType.cash,
            amountTmt: 4000,
            date: d1,
            isDeleted: true,
          ),
        ],
        payments: [
          _payment(
              id: 'p',
              direction: PaymentDirection.received,
              method: PaymentMethod.cash,
              amountTmt: 1000,
              date: d1,
              isDeleted: true),
        ],
        expenses: [
          _expense(id: 'e', amountTmt: 2000, date: d1, isDeleted: true),
        ],
        adjustments: [
          _adj(
              id: 'a',
              direction: 'in',
              amountTmt: 3000,
              date: d1,
              isDeleted: true),
        ],
      );
      expect(l.events, isEmpty);
      expect(l.closingBalanceTmt, 0);
    });

    test('running balance is correct and events are oldest-first', () {
      final l = buildKassaLedger(
        openingCashTmt: 0,
        payments: [
          _payment(
              id: 'first',
              direction: PaymentDirection.received,
              method: PaymentMethod.cash,
              amountTmt: 1000,
              date: d1),
          _payment(
              id: 'second',
              direction: PaymentDirection.received,
              method: PaymentMethod.cash,
              amountTmt: 500,
              date: d2),
        ],
        expenses: const [],
        adjustments: const [],
      );
      expect(l.events.first.id, 'first');
      expect(l.events.first.runningBalanceTmt, 1000);
      expect(l.events.last.id, 'second');
      expect(l.events.last.runningBalanceTmt, 1500);
    });

    test('date window restricts which movements are listed', () {
      final l = buildKassaLedger(
        openingCashTmt: 0,
        payments: [
          _payment(
              id: 'in-window',
              direction: PaymentDirection.received,
              method: PaymentMethod.cash,
              amountTmt: 1000,
              date: d2),
          _payment(
              id: 'before',
              direction: PaymentDirection.received,
              method: PaymentMethod.cash,
              amountTmt: 9999,
              date: d1),
        ],
        expenses: const [],
        adjustments: const [],
        from: d2,
        to: d3,
      );
      expect(l.events.map((e) => e.id), ['in-window']);
      expect(l.events.single.runningBalanceTmt, 10999);
      expect(l.totalInTmt, 1000);
      expect(l.closingBalanceTmt, 10999);
    });

    test('due entries do not move cash', () {
      final l = buildKassaLedger(
        openingCashTmt: 0,
        entries: [
          _entry(
            id: 'due',
            type: EntryType.receivable,
            settlement: SettlementType.due,
            amountTmt: 1000,
            date: d1,
          ),
        ],
        payments: const [],
        expenses: const [],
        adjustments: const [],
      );

      expect(l.events, isEmpty);
      expect(l.closingBalanceTmt, 0);
    });

    test('dueCash entries move cash opposite to cash-settled entries', () {
      final l = buildKassaLedger(
        openingCashTmt: 10000,
        entries: [
          _entry(
            id: 'lent',
            type: EntryType.receivable,
            settlement: SettlementType.dueCash,
            amountTmt: 3000,
            date: d1,
          ),
          _entry(
            id: 'borrowed',
            type: EntryType.payable,
            settlement: SettlementType.dueCash,
            amountTmt: 5000,
            date: d2,
          ),
        ],
        payments: const [],
        expenses: const [],
        adjustments: const [],
      );

      expect(l.events.map((e) => e.kind), [
        KassaSourceKind.dueCashOut,
        KassaSourceKind.dueCashIn,
      ]);
      expect(l.events.map((e) => e.signedAmountTmt), [-3000, 5000]);
      expect(l.totalInTmt, 5000);
      expect(l.totalOutTmt, 3000);
      expect(l.closingBalanceTmt, 12000);
    });
  });
}
