import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/contacts/domain/contact_statement.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';

Entry _entry({
  required String id,
  required EntryType type,
  required int amount,
  required DateTime date,
  DateTime? createdAt,
  String currency = 'TMT',
  SettlementType settlementType = SettlementType.due,
}) {
  return Entry(
    id: id,
    contactId: 'c1',
    entryType: type,
    amount: amount,
    currency: currency,
    rate: 20,
    amountTmt: currency == 'TMT' ? amount : amount * 20,
    amountUsd: currency == 'USD' ? amount : amount ~/ 20,
    settlementType: settlementType,
    entryDate: date,
    status: EntryStatus.open,
    createdAt: createdAt ?? date,
    updatedAt: date,
  );
}

Payment _payment({
  required String id,
  required PaymentDirection direction,
  required int amount,
  required DateTime date,
  DateTime? createdAt,
  String currency = 'TMT',
}) {
  return Payment(
    id: id,
    contactId: 'c1',
    direction: direction,
    amount: amount,
    currency: currency,
    rate: 20,
    amountTmt: currency == 'TMT' ? amount : amount * 20,
    amountUsd: currency == 'USD' ? amount : amount ~/ 20,
    method: PaymentMethod.cash,
    paymentDate: date,
    createdAt: createdAt ?? date,
    updatedAt: date,
  );
}

void main() {
  final d1 = DateTime(2026, 1, 1);
  final d2 = DateTime(2026, 1, 2);
  final d3 = DateTime(2026, 1, 3);

  group('buildContactStatement', () {
    test('single receivable entry → running balance is positive (they owe me)',
        () {
      final rows = buildContactStatement(
        entries: [
          _entry(id: 'e1', type: EntryType.receivable, amount: 1000, date: d1)
        ],
        payments: const [],
        displayCurrency: 'TMT',
      );

      expect(rows, hasLength(1));
      expect(rows.first.runningBalance, 1000);
      expect(rows.first.kind, StatementEventKind.receivableEntry);
    });

    test('dueCash receivable reconciles as an ordinary receivable in statement',
        () {
      final rows = buildContactStatement(
        entries: [
          _entry(
            id: 'loan',
            type: EntryType.receivable,
            amount: 30000,
            date: d1,
            settlementType: SettlementType.dueCash,
          ),
        ],
        payments: [
          _payment(
            id: 'pay',
            direction: PaymentDirection.received,
            amount: 10000,
            date: d2,
          ),
        ],
        displayCurrency: 'TMT',
      );

      expect(rows.last.runningBalance, 20000);
    });

    test('cash entry appears but does not change running balance', () {
      final entries = [
        _entry(
          id: 'due-receivable',
          type: EntryType.receivable,
          amount: 1000,
          date: d1,
          settlementType: SettlementType.due,
        ),
        _entry(
          id: 'cash-sale',
          type: EntryType.receivable,
          amount: 500,
          date: d2,
          settlementType: SettlementType.cash,
        ),
        _entry(
          id: 'due-payable',
          type: EntryType.payable,
          amount: 300,
          date: d3,
          settlementType: SettlementType.due,
        ),
      ];

      final rows = buildContactStatement(
        entries: entries,
        payments: const [],
        displayCurrency: 'TMT',
      );

      expect(rows.map((row) => row.id), [
        'due-receivable',
        'cash-sale',
        'due-payable',
      ]);
      expect(rows[1].amount, 500);
      expect(rows.map((row) => row.runningBalance), [1000, 1000, 700]);

      final totalReceivable = entries
          .where(
            (entry) =>
                entry.entryType == EntryType.receivable &&
                entry.settlementType != SettlementType.cash,
          )
          .fold<int>(0, (sum, entry) => sum + entry.amountTmt);
      final totalPayable = entries
          .where(
            (entry) =>
                entry.entryType == EntryType.payable &&
                entry.settlementType != SettlementType.cash,
          )
          .fold<int>(0, (sum, entry) => sum + entry.amountTmt);
      expect(rows.last.runningBalance, totalReceivable - totalPayable);
    });

    test('single payable entry → running balance is negative (I owe them)', () {
      final rows = buildContactStatement(
        entries: [
          _entry(id: 'e1', type: EntryType.payable, amount: 1000, date: d1)
        ],
        payments: const [],
        displayCurrency: 'TMT',
      );

      expect(rows.first.runningBalance, -1000);
      expect(rows.first.kind, StatementEventKind.payableEntry);
    });

    test('receivable then partial payment received reduces the balance', () {
      final rows = buildContactStatement(
        entries: [
          _entry(id: 'e1', type: EntryType.receivable, amount: 1000, date: d1)
        ],
        payments: [
          _payment(
              id: 'p1',
              direction: PaymentDirection.received,
              amount: 400,
              date: d2),
        ],
        displayCurrency: 'TMT',
      );

      expect(rows, hasLength(2));
      expect(rows[0].kind, StatementEventKind.receivableEntry);
      expect(rows[0].runningBalance, 1000);
      expect(rows[1].kind, StatementEventKind.paymentReceived);
      expect(rows[1].runningBalance, 600); // 1000 - 400
    });

    test('payable then payment sent reduces what I owe', () {
      final rows = buildContactStatement(
        entries: [
          _entry(id: 'e1', type: EntryType.payable, amount: 1000, date: d1)
        ],
        payments: [
          _payment(
              id: 'p1',
              direction: PaymentDirection.sent,
              amount: 700,
              date: d2),
        ],
        displayCurrency: 'TMT',
      );

      expect(rows[0].runningBalance, -1000);
      expect(rows[1].runningBalance, -300); // -1000 + 700
    });

    test(
        'final running balance equals net (receivables - payables - received + sent)',
        () {
      final entries = [
        _entry(id: 'e1', type: EntryType.receivable, amount: 1000, date: d1),
        _entry(id: 'e2', type: EntryType.payable, amount: 300, date: d2),
      ];
      final payments = [
        _payment(
            id: 'p1',
            direction: PaymentDirection.received,
            amount: 250,
            date: d3),
      ];

      final rows = buildContactStatement(
        entries: entries,
        payments: payments,
        displayCurrency: 'TMT',
      );

      // net = +1000 - 300 - 250 = 450
      expect(rows.last.runningBalance, 450);
    });

    test(
        'same-currency overpayment leaves a negative balance (credit owed back)',
        () {
      final rows = buildContactStatement(
        entries: [
          _entry(id: 'e1', type: EntryType.receivable, amount: 1000, date: d1)
        ],
        payments: [
          _payment(
              id: 'p1',
              direction: PaymentDirection.received,
              amount: 1200,
              date: d2),
        ],
        displayCurrency: 'TMT',
      );

      // 1000 - 1200 = -200 → I now owe them 200 (their credit / my payable)
      expect(rows.last.runningBalance, -200);
    });

    test(
        'same-date entry is ordered before same-date payment in the running sum',
        () {
      // Entry and payment on the same day: the debt must be counted before the
      // payment that settles it, otherwise the running balance dips negative.
      final rows = buildContactStatement(
        entries: [
          _entry(id: 'e1', type: EntryType.receivable, amount: 500, date: d1)
        ],
        payments: [
          _payment(
              id: 'p1',
              direction: PaymentDirection.received,
              amount: 500,
              date: d1),
        ],
        displayCurrency: 'TMT',
      );

      expect(rows[0].kind, StatementEventKind.receivableEntry);
      expect(rows[0].runningBalance, 500);
      expect(rows[1].kind, StatementEventKind.paymentReceived);
      expect(rows[1].runningBalance, 0);
    });

    test('same-date rows are ordered stably by createdAt', () {
      final rows = buildContactStatement(
        entries: [
          _entry(
            id: 'later',
            type: EntryType.receivable,
            amount: 500,
            date: d1,
            createdAt: d1.add(const Duration(hours: 12)),
          ),
        ],
        payments: [
          _payment(
            id: 'earlier',
            direction: PaymentDirection.sent,
            amount: 200,
            date: d1,
            createdAt: d1.add(const Duration(hours: 8)),
          ),
        ],
        displayCurrency: 'TMT',
      );

      expect(rows.map((row) => row.id), ['earlier', 'later']);
      expect(rows.map((row) => row.runningBalance), [200, 700]);
    });

    test('USD display currency uses amountUsd snapshots', () {
      final rows = buildContactStatement(
        entries: [
          _entry(
              id: 'e1',
              type: EntryType.receivable,
              amount: 100,
              date: d1,
              currency: 'USD'),
        ],
        payments: const [],
        displayCurrency: 'USD',
      );

      expect(rows.first.amount, 100);
      expect(rows.first.runningBalance, 100);
    });

    test('empty inputs produce no rows', () {
      final rows = buildContactStatement(
        entries: const [],
        payments: const [],
        displayCurrency: 'TMT',
      );
      expect(rows, isEmpty);
    });
  });
}
